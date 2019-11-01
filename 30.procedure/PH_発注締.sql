SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

if exists (select * from dbo.sysobjects where id = object_id(N'[PH_発注締]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PH_発注締
GO

CREATE             PROCEDURE PH_発注締
			@apstrSyoriTime			VARCHAR(5)						--処理起動時間
AS

--************************************************************************
--******  関数名		: PH_発注締
--******  版数		    : 001
--******  機能概要   	: 発注締データの取得
--******  引数	    	: 
--******  戻り値		:
--******  備考	    	:
--******  更新履歴　	: 2001/03/05 Ver 001 by 志藤
--******  更新履歴　	: 2001/10/03 Ver 002 発注締時間の設定変更対応 by 志藤
--******  更新履歴　	: 2002/05/23 Rev 1.2.0 発注日をソート順に追加 by 山村
--******  更新履歴　	: 2002/06/04 Rev 1.3.0 項目追加(単価単位) by 山村
--******  更新履歴　	: 2002/07/16 Rev 1.4.0 項目追加(店舗FAX番号) by 山村
--******  更新履歴　	: 2004/08/20 Rev 1.5.0 項目追加(部門名称) by toho大森
--******  更新履歴　	: 2005/05/17 Rev 5.5.17 科目指定発注対応 By 山村
--******  更新履歴　	: 2005/07/15 Rev 5.7.15 配送部門対応 By 山村
--******  更新履歴　	: 2007/06/19 Rev 7.6.19 取得項目追加(摘要CD,摘要文言),ORDERBYより発注日削除 By 山村
--******  更新履歴　	: 2009/03/21 Rev 9.3.21 発注締関連全体のレスポンス向上のため、ここで営業所を取得 By 山村
--************************************************************************

/* VM_企業店舗食材からの抽出を行う */


	SELECT
		H_発注F.ID,
		H_発注F.企業CD,
		H_発注F.店舗CD,
		H_発注F.部門CD,
		H_発注F.仕入先CD,
--		H_発注F.営業所CD,
		IsNull(M_仕入先営業所設定.営業所CD,0) 営業所CD,
		H_発注F.二次店仕入先CD,
		H_発注F.発注日,
		H_発注F.納品日,
		H_発注F.企業伝票番号,
		H_発注F.仕入先伝票番号,
		H_発注F.企業食材CD,
		H_発注F.発注数量,
		H_発注F.発注金額,
		H_発注F.締日時,
		H_発注F.ﾕｰｻﾞID,
		M_店舗仕入先選択.自動検品区分,
		"業者食材CD"=
			CASE
				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
				     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.業者食材CD
				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
				     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.新業者食材CD
			END,
		"本部単価"	=
			CASE
				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
				     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > REPLACE(H_発注F.納品日,'/','') THEN 
						(CASE
							WHEN REPLACE(VM_企業店舗食材.新単価開始日,'/','') IS NULL OR  
							     REPLACE(VM_企業店舗食材.新単価開始日,'/','') > REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.本部旧売価
							WHEN REPLACE(VM_企業店舗食材.新単価開始日,'/','') <= REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.本部新売価
							ELSE 0
						END)
				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= REPLACE(H_発注F.納品日,'/','') THEN 
						(CASE
							WHEN REPLACE(VM_企業店舗食材.新新単価開始日,'/','') IS NULL OR  
							     REPLACE(VM_企業店舗食材.新新単価開始日,'/','') > REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.新本部旧売価
							WHEN REPLACE(VM_企業店舗食材.新新単価開始日,'/','') <= REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.新本部新売価
							ELSE 0
						END)
				ELSE 0
			END,
		"店舗単価"	=
			CASE
				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
				     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > REPLACE(H_発注F.納品日,'/','') THEN 
						(CASE
							WHEN REPLACE(VM_企業店舗食材.新単価開始日,'/','') IS NULL OR  
							     REPLACE(VM_企業店舗食材.新単価開始日,'/','') > REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.店舗旧売価
							WHEN REPLACE(VM_企業店舗食材.新単価開始日,'/','') <= REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.店舗新売価
							ELSE 0
						END)
				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= REPLACE(H_発注F.納品日,'/','') THEN 
						(CASE
							WHEN REPLACE(VM_企業店舗食材.新新単価開始日,'/','') IS NULL OR  
							     REPLACE(VM_企業店舗食材.新新単価開始日,'/','') > REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.新店舗旧売価
							WHEN REPLACE(VM_企業店舗食材.新新単価開始日,'/','') <= REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.新店舗新売価
							ELSE 0
						END)
				ELSE 0
			END,
		"発注入数" =
			CASE
				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
				     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.発注入数
				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
				     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.新発注入数
			END,
		"科目CD" =
			CASE WHEN H_発注F.科目CD <> 0 THEN H_発注F.科目CD
			ELSE
				CASE
					WHEN M_大分類.科目CD IS NULL THEN 0
					ELSE M_大分類.科目CD
				END
			END,
		M_企業仕入先.発注区分,
		M_企業.企業名称,
		M_店舗.店舗名称,
		発注単位.単位名称,
		M_企業仕入先.合計端数桁数,
		M_企業仕入先.合計端数処理区分,
		"消費税区分" =
			CASE
				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
				     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.消費税区分
				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
				     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.新消費税区分
			END,
		M_企業仕入先.消費税端数桁数,
		M_企業仕入先.消費税端数処理区分,
		VM_企業店舗食材.企業食材名称,
		VM_企業店舗食材.企業名称,
		VM_企業店舗食材.店舗名称,
		"規格" =
			CASE
				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
				     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.規格
				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
				     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.新規格
			END,
		"単価単位" = 単価単位.単位名称,
		M_店舗.FAX番号,
		M_部門.部門名称,
		"配送ﾊﾟﾀｰﾝCD" =
			CASE
				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
				     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.配送ﾊﾟﾀｰﾝCD
				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
				     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.新配送ﾊﾟﾀｰﾝCD
			END,
		H_発注F.摘要CD,
		H_発注F.摘要文言

	FROM 
		((((H_発注F INNER JOIN M_企業仕入先 ON H_発注F.仕入先CD = M_企業仕入先.仕入先CD AND H_発注F.企業CD = M_企業仕入先.企業CD)
		INNER JOIN M_店舗仕入先選択 ON H_発注F.店舗CD = M_店舗仕入先選択.店舗CD AND H_発注F.仕入先CD = M_店舗仕入先選択.仕入先CD 
		AND H_発注F.企業CD = M_店舗仕入先選択.企業CD)
		INNER JOIN M_企業 ON H_発注F.企業CD = M_企業.企業CD)
		INNER JOIN M_店舗 ON H_発注F.企業CD = M_店舗.企業CD AND H_発注F.店舗CD = M_店舗.店舗CD)
		INNER JOIN (VM_企業店舗食材 LEFT JOIN M_大分類 ON VM_企業店舗食材.大分類CD = M_大分類.大分類CD
		AND VM_企業店舗食材.企業CD = M_大分類.企業CD) ON H_発注F.企業食材CD = VM_企業店舗食材.企業食材CD 
		AND H_発注F.店舗CD = VM_企業店舗食材.店舗CD	AND H_発注F.企業CD = VM_企業店舗食材.企業CD
		AND 
			(CASE
				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
				     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.仕入先CD
				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
				     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.新仕入先CD
				ELSE 0
			END) = H_発注F.仕入先CD
		AND 
			(CASE
				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
				     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > REPLACE(H_発注F.納品日,'/','') THEN 
						(CASE
							WHEN REPLACE(VM_企業店舗食材.新二次店開始日,'/','') IS NULL OR  
							     REPLACE(VM_企業店舗食材.新二次店開始日,'/','') > REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.二次店仕入先CD
							WHEN REPLACE(VM_企業店舗食材.新二次店開始日,'/','') <= REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.二次店新仕入先CD
							ELSE 0
						END)
				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= REPLACE(H_発注F.納品日,'/','') THEN 
						(CASE
							WHEN REPLACE(VM_企業店舗食材.新新二次店開始日,'/','') IS NULL OR  
							     REPLACE(VM_企業店舗食材.新新二次店開始日,'/','') > REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.新二次店仕入先CD
							WHEN REPLACE(VM_企業店舗食材.新新二次店開始日,'/','') <= REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.新二次店新仕入先CD
							ELSE 0
						END)
				ELSE 0
			END) = H_発注F.二次店仕入先CD
		LEFT JOIN M_単位 発注単位 ON
		(CASE
			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.発注単位
			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.新発注単位
			ELSE 0
		END) = 発注単位.単位CD
		LEFT JOIN M_単位 単価単位 ON
		(CASE
			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.単価単位
			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.新単価単位
			ELSE 0
		END) = 単価単位.単位CD
		LEFT JOIN M_部門 ON H_発注F.企業CD = M_部門.企業CD AND H_発注F.店舗CD = M_部門.店舗CD AND H_発注F.部門CD = M_部門.部門CD
		LEFT JOIN M_仕入先営業所設定 ON H_発注F.企業CD=M_仕入先営業所設定.企業CD AND H_発注F.店舗CD=M_仕入先営業所設定.店舗CD AND H_発注F.仕入先CD=M_仕入先営業所設定.仕入先CD
	WHERE
		H_発注F.本部配送部門CD = 0 AND H_発注F.発注締ﾌﾗｸﾞ = 0 AND H_発注F.発注数量 <> 0 AND
		(CASE
			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > REPLACE(H_発注F.納品日,'/','') THEN REPLACE(VM_企業店舗食材.取扱開始日,'/','')
	     				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= REPLACE(H_発注F.納品日,'/','') THEN REPLACE(VM_企業店舗食材.新取扱開始日,'/','')
		END) <= REPLACE(H_発注F.納品日,'/','')
		AND
			(CASE
				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
				     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > REPLACE(H_発注F.納品日,'/','') THEN REPLACE(VM_企業店舗食材.取扱終了日,'/','')
	     				WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= REPLACE(H_発注F.納品日,'/','') THEN REPLACE(VM_企業店舗食材.新取扱終了日,'/','')
			END) >= REPLACE(H_発注F.納品日,'/','')

	ORDER BY H_発注F.企業CD,H_発注F.仕入先CD,M_仕入先営業所設定.営業所CD,H_発注F.二次店仕入先CD,H_発注F.店舗CD,H_発注F.部門CD,H_発注F.納品日,M_大分類.科目CD,H_発注F.企業食材CD

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

