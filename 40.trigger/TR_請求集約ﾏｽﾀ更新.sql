SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

DROP  TRIGGER [dbo].[TR_請求集約ﾏｽﾀ更新]
GO

CREATE  TRIGGER [dbo].[TR_請求集約ﾏｽﾀ更新]
ON 	[dbo].[D_請求集約]
FOR INSERT,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_請求個別ﾏｽﾀ更新
■	機能概要	:	[D_請求集約]追加・削除時の履歴保持対応
■	備考		:
■	更新履歴	: 	2015/07/28 	新規作成 by 森川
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
		/* DELETEDテーブルからデータ取得(集約元) */
		SELECT
			DELETED.[企業区分]
		  , DELETED.[企業CD]
		  , DELETED.[店舗CD]
		FROM
		  DELETED
		UNION
		/* DELETEDテーブルからデータ取得(集約先) */
		SELECT
			CASE WHEN DELETED.[企業区分] = 2 THEN 3 ELSE 2 END AS 企業区分
		  , DELETED.[集約企業CD] AS 企業CD
		  , 0 AS 店舗CD
		FROM
		  DELETED
		UNION
		/* INSERTEDテーブルからデータ取得(集約元) */
		SELECT
			INSERTED.[企業区分]
		  , INSERTED.[企業CD]
		  , INSERTED.[店舗CD]
		FROM
		  INSERTED
		UNION
		/* INSERTEDテーブルからデータ取得(集約先) */
		SELECT
		   CASE WHEN INSERTED.[企業区分] = 2 THEN 3 ELSE 2 END AS 企業区分
		  , INSERTED.[集約企業CD] AS 企業CD
		  , 0 AS 店舗CD
		FROM
		  INSERTED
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
