
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

DROP  TRIGGER [dbo].[TR_請求個別ﾏｽﾀ更新]
GO

CREATE  TRIGGER [dbo].[TR_請求個別ﾏｽﾀ更新]
ON 	[dbo].[D_請求個別]
FOR INSERT,UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_請求個別ﾏｽﾀ更新
■	機能概要	:	[D_請求個別]追加・変更・削除時の履歴保持対応
■	備考		:
■	更新履歴	: 	2015/07/28 	新規作成 by 森川
■	        	: 	2015/10/01 	更新日付が変わらない場合は[L_請求マスタ変更日]への登録対象外
■	        	: 	            ※入金取込(gdp050)による更新分を除外する為 by 鈴木
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @varSysDate		varchar(10)		/* ｼｽﾃﾑ日付(yyyy/mm/dd) */
	
	/* SYSTEM日付取得 */
	SET @varSysDate = CONVERT(varchar,GETDATE(),111)

	/* [L_請求マスタ変更日]の登録 */
	INSERT INTO [dbo].[L_請求マスタ変更日] ([企業区分], [企業CD], [店舗CD], [変更日付])
	SELECT
		 TEMP.企業区分
		,TEMP.企業CD
		,TEMP.店舗CD
		,@varSysDate
	FROM (
		/* DELETEDテーブルからデータ取得(請求書発行しない店舗の場合、企業のレコードをセットする) */
		SELECT
		   DELETED.[企業区分]
		  , CASE WHEN (DELETED.[請求書発行区分] = 1 OR DELETED.[上位企業CD]  = 0) THEN DELETED.[企業CD]
		    ELSE DELETED.[上位企業CD] END AS 企業CD
		  , CASE WHEN DELETED.[請求書発行区分] = 1 THEN DELETED.[店舗CD] 
				 WHEN DELETED.[上位企業CD]  <> 0 THEN DELETED.[上位店舗CD]
			ELSE 0 END AS 店舗CD
		FROM
		  DELETED
		WHERE
		  NOT EXISTS (
		    SELECT *
			FROM INSERTED
			WHERE INSERTED.企業区分 = DELETED.企業区分
			AND INSERTED.企業CD = DELETED.企業CD
			AND INSERTED.設定区分 = DELETED.設定区分
			AND INSERTED.店舗CD = DELETED.店舗CD
			AND INSERTED.業者企業CD = DELETED.業者企業CD
			AND INSERTED.更新日付 = DELETED.更新日付
	      )
		UNION
		/* INSERTEDテーブルからデータ取得(請求書発行しない店舗の場合、企業のレコードをセットする) */
		SELECT
		   INSERTED.[企業区分]
		  , CASE WHEN (INSERTED.[請求書発行区分] = 1 OR INSERTED.[上位企業CD]  = 0) THEN INSERTED.[企業CD]
				 ELSE INSERTED.[上位企業CD] END AS 企業CD
		  , CASE WHEN INSERTED.[請求書発行区分] = 1 THEN INSERTED.[店舗CD] 
				 WHEN INSERTED.[上位企業CD]  <> 0 THEN INSERTED.[上位店舗CD]
			ELSE 0 END AS 店舗CD
		FROM
		  INSERTED
		WHERE
		  NOT EXISTS (
		    SELECT *
			FROM DELETED
			WHERE INSERTED.企業区分 = DELETED.企業区分
			AND INSERTED.企業CD = DELETED.企業CD
			AND INSERTED.設定区分 = DELETED.設定区分
			AND INSERTED.店舗CD = DELETED.店舗CD
			AND INSERTED.業者企業CD = DELETED.業者企業CD
			AND INSERTED.更新日付 = DELETED.更新日付
	      )
	) AS TEMP
	WHERE NOT EXISTS (
		SELECT * FROM [L_請求マスタ変更日]
		WHERE [L_請求マスタ変更日].[企業区分] = TEMP.企業区分
		AND [L_請求マスタ変更日].[企業CD] = TEMP.企業CD
		AND [L_請求マスタ変更日].[店舗CD] = TEMP.店舗CD
		AND [L_請求マスタ変更日].[変更日付] = @varSysDate
	)

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
