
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
 *	機能概要	: 現在時刻より1時間前から2時間前までの [Z_バッチ起動サービス管理].[ステータス] = 0 (コマンド受信前) レコードを検知してメールを送信する。
 *	引数		: なし
 *	戻値		: 0：正常終了、99：異常終了
 *	備考		: 1時間間隔で自動実行されることを想定。
 *	更新履歴	: Rev 20.8.4   【保守】No.179 勤怠エラーについて 新規作成 by 松尾
 ************************************************************************/

SET NoCount ON

/*------------------*/
/*  定  義          */
/*------------------*/
DECLARE @shoriId bigint			--処理ID
DECLARE @dateTimeNow datetime	--現在時刻
SET @dateTimeNow = GETDATE()
DECLARE @datetimeFrom datetime = DATEADD(hour, -2, @dateTimeNow)
DECLARE @datetimeTo   datetime = DATEADD(hour, -1, @dateTimeNow)

	/* ---------------------------------------- */  
	/* L_ﾒｰﾙＦへの登録対象情報取得              */
	/* ---------------------------------------- */
	DECLARE @numCount int = 0
	SELECT @numCount = COUNT(*)
	  FROM [Z_バッチ起動サービス管理] WITH(NOLOCK)
	 WHERE [ステータス] = 0
	   AND [実行日時] BETWEEN @datetimeFrom AND @datetimeTo

	IF @@ERROR <> 0 GOTO Error_EndProc
	
	IF @numCount > 0
	BEGIN
		--トランザクション
		BEGIN TRANSACTION	

		/* ---------------------------------------- */  
		/* L_ﾒｰﾙＦへの登録処理                      */
		/* ---------------------------------------- */  
		INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
		VALUES ('AspitBatchStartService', 'err-aspit@cosmicb.co.jp', 0,  '～PZ_バッチ起動失敗メール送信異常終了 ～', 0)

		IF @@ERROR <> 0 GOTO Error_Rollback

		INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
		VALUES ('AspitBatchStartService', 'err-aspit@cosmicb.co.jp', 1,  '実行日時 ' + FORMAT(@datetimeFrom, 'yyyy/MM/dd HH:mm:ss.fff') + ' ～ ' + FORMAT(@datetimeTo, 'yyyy/MM/dd HH:mm:ss.fff') + ' の間にエラーデータが存在します。', 0)

		IF @@ERROR <> 0 GOTO Error_Rollback

		INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
		VALUES ('AspitBatchStartService', 'err-aspit@cosmicb.co.jp', 99999,  '上記の時間帯について、[Z_バッチ起動サービス管理] の [ステータス] = 0 のレコードを確認してください。', 0)

		IF @@ERROR <> 0 GOTO Error_Rollback

		--コミット
		COMMIT TRANSACTION
	END
	RETURN 0

Error_Rollback:
	--ロールバック
	ROLLBACK TRANSACTION

Error_EndProc:
	RETURN 99
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO