
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[PZ_バッチ起動失敗メール送信]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[PZ_バッチ起動失敗メール送信]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE  PROCEDURE [dbo].[PZ_バッチ起動失敗メール送信]

AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PZ_バッチ起動失敗メール送信
 *	機能概要	: 現在時刻より1時間以上前の [Z_バッチ起動サービス管理].[ステータス] = 0 (コマンド受信前) レコードを検知してメールを送信する。
 *	引数		: なし
 *	戻値		: なし
 *	備考		: 
 *	更新履歴	: Rev 20.8.4   【保守】No.179 勤怠エラーについて 新規作成 by 松尾
 ************************************************************************/

SET NoCount ON

/*------------------*/
/*  定  義          */
/*------------------*/
DECLARE @shoriId bigint			--処理ID
DECLARE @baseTime datetime		--基準日時（現在時刻より1時間前)
SET @baseTime = DATEADD(hour, -1, GETDATE())

	/* ---------------------------------------- */  
	/* L_ﾒｰﾙＦへの登録対象情報取得          */
	/* ---------------------------------------- */
	DECLARE TEMP CURSOR FOR
		SELECT 処理ID
		  FROM [Z_バッチ起動サービス管理] WITH(NOLOCK)
		 WHERE [ステータス] = 0
		   AND [実行日時]  <= @baseTime
		 ORDER BY [処理ID]

	IF @@ERROR <> 0 GOTO Error_EndProc

	OPEN TEMP;
	FETCH NEXT FROM TEMP
	INTO @shoriId;
	
	IF @@FETCH_STATUS = 0
	BEGIN
		--トランザクション
		BEGIN TRANSACTION	

		/* ---------------------------------------- */  
		/* L_ﾒｰﾙＦへの登録処理                      */
		/* ---------------------------------------- */  
		INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
		VALUES ('AspitBatchStartService', 'err-aspit@cosmicb.co.jp', 0,  '～PZ_バッチ起動失敗メール送信異常終了 ～', 0)

		IF @@ERROR <> 0 GOTO Error_Rollback

		DECLARE @numCount int = 0
		WHILE @@FETCH_STATUS = 0
		BEGIN
			SET @numCount= @numCount + 1
			INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
			VALUES ('AspitBatchStartService', 'err-aspit@cosmicb.co.jp', CONVERT(numeric(5, 0), @numCount),  '処理ID：' + CONVERT(varchar, @shoriId), 0)

			IF @@ERROR <> 0 GOTO Error_Rollback

			FETCH NEXT FROM TEMP
			INTO @shoriId;
		END

		INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
		VALUES ('AspitBatchStartService', 'err-aspit@cosmicb.co.jp', 99999,  '上記の処理IDについて、[Z_バッチ起動サービス管理]を確認してください。', 0)

		IF @@ERROR <> 0 GOTO Error_Rollback

		/* ---------------------------------------- */  
		/* Z_バッチ起動サービス管理のステータス更新 */
		/* ---------------------------------------- */  
		UPDATE [Z_バッチ起動サービス管理]
		   SET [ステータス] = 9
		 WHERE [ステータス] = 0
		   AND [実行日時]  <= @baseTime

		IF @@ERROR <> 0 GOTO Error_Rollback

		--コミット
		COMMIT TRANSACTION
	END
	CLOSE TEMP;
	DEALLOCATE TEMP;
	RETURN 0

Error_Rollback:
	--ロールバック
	ROLLBACK TRANSACTION

Error_EndProc:
	CLOSE TEMP;
	DEALLOCATE TEMP;
	RETURN 99
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO