if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PH_本部発注入力取得]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PH_本部発注入力取得]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE   PROCEDURE PH_本部発注入力取得
	 @intKigyouCd int			/* 企業CD */
	,@intShiireCd int			/* 仕入先CD */
	,@numShokuzaiCd varchar(13)	/* 企業食材CD */
	,@varNohinbi varchar(10)		/* 納品日 */
	,@varGyosyaSyokuzaiCD varchar(13)
AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PH_本部発注入力取得
//  版数	: 001
//  機能概要	: 地区マスタ・店舗マスタ・発注ファイル・企業店舗食材からデータを取得
//  引数	: 	@intKigyouCd 	企業CD
			@intShiireCd 		仕入先CD
			@numShokuzaiCd 	企業食材CD
			@varNohinbi		納品日
//  戻り値	:
//  備考	:
//  更新履歴　: 2001/03/30 	Ver 001 	by 大谷
//  更新履歴　: 2001/05/16 	Ver 002 食材CDのタイプ変更（数値→テキスト）による修正 	by 大谷
//  更新履歴　: 2002/07/10	Ver 003 業者食材CDを条件に追加 by 宮城
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       処理      	     */
/*------------------*/


	SELECT 
		M_地区.地区CD, 
		M_地区.地区名称, 
		M_店舗.店舗CD, 
		M_店舗.店舗名称, 
		Sum(CASE H_発注F.発注締ﾌﾗｸﾞ WHEN 1 THEN H_発注F.発注数量 ELSE 0 END) as 発注済量,
		Sum(CASE H_発注F.発注締ﾌﾗｸﾞ WHEN 0 THEN H_発注F.発注数量 ELSE 0 END) as 発注量,
		MAX(CASE H_発注F.発注締ﾌﾗｸﾞ WHEN 0 THEN H_発注F.更新日付 END) as 更新日,
		CASE WHEN VM_企業店舗食材.新単価開始日>@varNohinbi THEN 
			VM_企業店舗食材.本部旧売価 
	          ELSE  
			VM_企業店舗食材.本部新売価 
		END,
		CASE WHEN VM_企業店舗食材.新二次店開始日>@varNohinbi THEN 
			VM_企業店舗食材.二次店仕入先CD 
	          ELSE  
			VM_企業店舗食材.二次店新仕入先CD 
		END,
		MAX(CASE H_発注F.発注締ﾌﾗｸﾞ WHEN 0 THEN H_発注F.ID ELSE 0 END) as IDKey
	FROM 
		((M_地区 
	INNER JOIN M_店舗 
	ON 
		(M_地区.企業CD = M_店舗.企業CD) 
	AND 	(M_地区.地区CD = M_店舗.地区CD)) 
	INNER JOIN VM_企業店舗食材 
	ON 
		(M_店舗.企業CD = VM_企業店舗食材.企業CD) 
	AND 	(M_店舗.店舗CD = VM_企業店舗食材.店舗CD)) 
	LEFT JOIN H_発注F 
	ON 
		(VM_企業店舗食材.企業CD = H_発注F.企業CD) 
	AND 	(VM_企業店舗食材.店舗CD = H_発注F.店舗CD) 
	AND 	(VM_企業店舗食材.仕入先CD = H_発注F.仕入先CD) 
	AND 	(VM_企業店舗食材.企業食材CD = H_発注F.企業食材CD)
	AND 	(H_発注F.納品日 =@varNohinbi)
	WHERE 
		VM_企業店舗食材.企業CD=@intKigyouCd 
	AND 	VM_企業店舗食材.企業食材CD=@numShokuzaiCd 
	AND 	VM_企業店舗食材.新仕入先開始日>@varNohinbi
	AND 	VM_企業店舗食材.仕入先CD=@intShiireCd
	AND 	VM_企業店舗食材.業者食材CD=@varGyosyaSyokuzaiCD
	GROUP BY 
		M_地区.地区CD, 
		M_地区.地区名称, 
		M_店舗.店舗CD, 
		M_店舗.店舗名称, 
		VM_企業店舗食材.新単価開始日,
		VM_企業店舗食材.新二次店開始日,
		VM_企業店舗食材.本部新売価,
		VM_企業店舗食材.本部旧売価,
		VM_企業店舗食材.二次店仕入先CD,
		VM_企業店舗食材.二次店新仕入先CD

	UNION SELECT 
		M_地区.地区CD, 
		M_地区.地区名称, 
		M_店舗.店舗CD, 
		M_店舗.店舗名称, 
		Sum(CASE 発注締ﾌﾗｸﾞ WHEN 1 THEN H_発注F.発注数量 ELSE 0 END) as 発注済量,
		Sum(CASE 発注締ﾌﾗｸﾞ WHEN 0 THEN H_発注F.発注数量 ELSE 0 END) as 発注量,
		MAX(CASE H_発注F.発注締ﾌﾗｸﾞ WHEN 0 THEN H_発注F.更新日付 END) as 更新日,
		CASE WHEN VM_企業店舗食材.新新単価開始日>@varNohinbi THEN 
			VM_企業店舗食材.新本部旧売価 
	          ELSE 
			VM_企業店舗食材.新本部新売価 
		END,
		CASE WHEN VM_企業店舗食材.新新二次店開始日>@varNohinbi THEN 
			VM_企業店舗食材.新二次店仕入先CD 
	          ELSE  
			VM_企業店舗食材.新二次店新仕入先CD 
		END,
		MAX(CASE H_発注F.発注締ﾌﾗｸﾞ WHEN 0 THEN H_発注F.ID ELSE 0 END) as IDKey
	FROM 
		((M_地区 
	INNER JOIN M_店舗 
	ON 
		(M_地区.企業CD = M_店舗.企業CD) 
	AND 	(M_地区.地区CD = M_店舗.地区CD)) 
	INNER JOIN VM_企業店舗食材 
	ON 
		(M_店舗.企業CD = VM_企業店舗食材.企業CD) 
	AND 	(M_店舗.店舗CD = VM_企業店舗食材.店舗CD)) 
	LEFT JOIN H_発注F 
	ON 
		(VM_企業店舗食材.企業CD = H_発注F.企業CD) 
	AND 	(VM_企業店舗食材.店舗CD = H_発注F.店舗CD) 
	AND 	(VM_企業店舗食材.新仕入先CD = H_発注F.仕入先CD) 
	AND 	(VM_企業店舗食材.企業食材CD = H_発注F.企業食材CD)
	AND 	(H_発注F.納品日 =@varNohinbi)
	WHERE 
		VM_企業店舗食材.企業CD=@intKigyouCd 
	AND 	VM_企業店舗食材.企業食材CD=@numShokuzaiCd 
	AND 	VM_企業店舗食材.新仕入先開始日<=@varNohinbi
	AND 	VM_企業店舗食材.新仕入先CD=@intShiireCd
	AND 	VM_企業店舗食材.新業者食材CD=@varGyosyaSyokuzaiCD
	GROUP BY 
		M_地区.地区CD, 
		M_地区.地区名称, 
		M_店舗.店舗CD, 
		M_店舗.店舗名称, 
		VM_企業店舗食材.新新単価開始日,
		VM_企業店舗食材.新新二次店開始日,
		VM_企業店舗食材.新本部新売価,
		VM_企業店舗食材.新本部旧売価,
		VM_企業店舗食材.新二次店仕入先CD,
		VM_企業店舗食材.新二次店新仕入先CD
	ORDER BY 
		M_地区.地区CD, 
		M_店舗.店舗CD




GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

