SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

if exists (select * from dbo.sysobjects where id = object_id(N'[PS_返品処理]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PS_返品処理
GO

CREATE             PROCEDURE PS_返品処理
					@apstrKoushinTime    varchar(19)	--更新日付
AS		

--************************************************************************
--******  関数名		: PS_返品処理
--******  版数		    : 001
--******  機能概要   	: 返品対象データの取得（企業からの新規伝票）
--******  引数	    	: 
--******  戻り値		:
--******  備考	    	:
--******  更新履歴  	: 2002/08/21 Rev 1.0.0 by 山村
--******            	: 2004/01/28 Rev 4.1.28 FTP業者以外はDAT作成しないように変更 by 山村
--******            	: 2011/02/02 Rev 11.2.2 Viewに存在しない食材情報を初期値に置き換え by 土井
--******            	: Rev 22.3.18  No.318 レスポンス改善対応（s-1144） by 鈴木
--************************************************************************


	SELECT
			S_仕入伝票HF.企業CD,
			ISNULL(VM_企業店舗食材.企業名称,'') AS 企業名称,
			S_仕入伝票HF.店舗CD,
			ISNULL(VM_企業店舗食材.店舗名称,'') AS 店舗名称,
			S_仕入伝票HF.部門CD,
			S_仕入伝票HF.仕入先CD,
			M_仕入先.仕入先名称,
			S_仕入伝票HF.仕入先営業所CD,
			S_仕入伝票HF.科目CD,
			S_仕入伝票HF.伝票区分,
			S_仕入伝票HF.仕入日,
			S_仕入伝票MF.企業伝票番号,
			S_仕入伝票MF.行番号,
			S_仕入伝票MF.企業食材CD,
			ISNULL(VM_企業店舗食材.企業食材名称,'') AS 企業食材名称,
			S_仕入伝票MF.業者食材CD,
			S_仕入伝票MF.仕入数量,
			S_仕入伝票MF.仕入単価,
			S_仕入伝票MF.仕入金額,
			"発注入数" =
				CASE
					WHEN VM_企業店舗食材.新仕入先開始日 IS NULL OR VM_企業店舗食材.新仕入先開始日 > S_仕入伝票HF.仕入日 
					THEN ISNULL(VM_企業店舗食材.発注入数,0)
					ELSE ISNULL(VM_企業店舗食材.新発注入数,0)
				END,
			ISNULL(発注単位.単位名称,'') AS 単位名称,
			"規格" =
				CASE
					WHEN VM_企業店舗食材.新仕入先開始日 IS NULL OR VM_企業店舗食材.新仕入先開始日 > S_仕入伝票HF.仕入日 
					THEN ISNULL(VM_企業店舗食材.規格,'')
					ELSE ISNULL(VM_企業店舗食材.新規格,'')
				END,
			"ﾊﾟｽ" = 
				CASE 
					WHEN S_仕入伝票HF.仕入先営業所CD = 0
					THEN CASE WHEN M_仕入先.発注区分=1 THEN M_仕入先.受注ﾃﾞｰﾀｻｰﾊﾞｰﾊﾟｽ ELSE '' END
					ELSE CASE WHEN M_仕入先営業所.発注区分=1 THEN M_仕入先営業所.受注ﾃﾞｰﾀｻｰﾊﾞｰﾊﾟｽ ELSE '' END
				END,
			S_仕入伝票HF.更新ﾌﾗｸﾞ,
			S_仕入伝票HF.精算仕入日
	FROM M_店舗 WITH(NOLOCK)
	INNER JOIN  S_仕入伝票HF 
		ON S_仕入伝票HF.企業CD = M_店舗.企業CD
		AND S_仕入伝票HF.店舗CD = M_店舗.店舗CD
		AND S_仕入伝票HF.更新ﾌﾗｸﾞ = 1
	INNER JOIN S_仕入伝票MF
		ON	S_仕入伝票HF.企業CD = S_仕入伝票MF.企業CD
		AND S_仕入伝票HF.企業伝票番号 = S_仕入伝票MF.企業伝票番号
	LEFT JOIN VM_企業店舗食材
		ON 	S_仕入伝票HF.企業CD = VM_企業店舗食材.企業CD 
        AND S_仕入伝票HF.店舗CD = VM_企業店舗食材.店舗CD 
        AND S_仕入伝票MF.企業食材CD = VM_企業店舗食材.企業食材CD 
		AND	CASE
				WHEN VM_企業店舗食材.新仕入先開始日 IS NULL OR VM_企業店舗食材.新仕入先開始日 > S_仕入伝票HF.仕入日 
				THEN VM_企業店舗食材.仕入先CD
				ELSE VM_企業店舗食材.新仕入先CD
			END = S_仕入伝票HF.仕入先CD
	LEFT JOIN M_仕入先 
		ON 	S_仕入伝票HF.仕入先CD = M_仕入先.仕入先CD
	LEFT JOIN M_仕入先営業所 
		ON 	S_仕入伝票HF.仕入先CD = M_仕入先営業所.仕入先CD
		AND S_仕入伝票HF.仕入先営業所CD = M_仕入先営業所.営業所CD
	LEFT JOIN M_単位 発注単位 ON
		CASE
			WHEN VM_企業店舗食材.新仕入先開始日 IS NULL OR VM_企業店舗食材.新仕入先開始日 > S_仕入伝票HF.仕入日 
			THEN VM_企業店舗食材.発注単位
			ELSE VM_企業店舗食材.新発注単位
		END = 発注単位.単位CD
	WHERE
		S_仕入伝票HF.更新日付 <= @apstrKoushinTime
	ORDER BY S_仕入伝票HF.仕入先CD,S_仕入伝票HF.仕入先営業所CD,S_仕入伝票HF.企業CD,S_仕入伝票HF.店舗CD,S_仕入伝票HF.部門CD,S_仕入伝票HF.企業伝票番号,S_仕入伝票MF.行番号 



GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

