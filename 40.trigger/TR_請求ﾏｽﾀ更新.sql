
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

DROP  TRIGGER [dbo].[TR_請求ﾏｽﾀ更新]
GO

CREATE  TRIGGER [dbo].[TR_請求ﾏｽﾀ更新]
ON 	[dbo].[D_請求]
FOR UPDATE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_請求ﾏｽﾀ更新
■	機能概要	:	[D_請求]変更時の履歴保持対応
■	備考		:
■	更新履歴	: 	2015/07/28 	新規作成 by 森川
■	        	: 	2015/10/01 	更新日付が変わらない場合は[L_請求マスタ変更日]への登録対象外
■	        	: 	            ※入金取込(gdp050)による更新分を除外する為 by 鈴木
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @Kigyo int
DECLARE @Tenpo int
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
		/* DELETEDテーブルからデータ取得 */
		SELECT
		   DELETED.[企業区分]
		  , CASE WHEN DELETED.[上位企業CD]  = 0 THEN DELETED.[企業CD] ELSE DELETED.[上位企業CD] END AS 企業CD
		  , CASE WHEN DELETED.[上位企業CD]  = 0 THEN 0 ELSE DELETED.[上位店舗CD] END AS 店舗CD
		FROM
		  DELETED
		WHERE
		  NOT EXISTS (
		    SELECT *
			FROM INSERTED
			WHERE INSERTED.企業区分 = DELETED.企業区分
			AND INSERTED.企業CD = DELETED.企業CD
			AND INSERTED.更新日付 = DELETED.更新日付
	      )
		UNION
		/* DELETEDテーブルからデータ取得（[D_請求集約]の集約元） */
		SELECT 
		   [D_請求集約].[企業区分]
		  ,[D_請求集約].[企業CD]
		  ,[D_請求集約].[店舗CD]
		FROM
			DELETED
		INNER JOIN [D_請求集約]
		  ON [D_請求集約].[企業区分] = CASE WHEN DELETED.[企業区分] = 2 THEN 3 WHEN DELETED.[企業区分] = 3 THEN 2 END
		  AND [D_請求集約].[集約企業CD] = DELETED.[企業CD]
		WHERE
		  NOT EXISTS (
		    SELECT *
			FROM INSERTED
			WHERE INSERTED.企業区分 = DELETED.企業区分
			AND INSERTED.企業CD = DELETED.企業CD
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
