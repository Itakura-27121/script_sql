IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[PB_勤怠実績不正データメール送信]') AND OBJECTPROPERTY(id, N'IsProcedure') = 1)
    DROP PROCEDURE [dbo].[PB_勤怠実績不正データメール送信]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE  PROCEDURE [dbo].[PB_勤怠実績不正データメール送信]

AS
/************************************************************************
 *  オブジェクト: [PB_勤怠実績不正データメール送信]
 *  機能概要    : （日付フォーマットが不正なB_勤怠実勢Fのレコードを検知してメールを送信する。）
 *  引数        : 無し
 *  戻り値      : 0：正常終了、99：異常終了
 *  備考        : （メールが届いた時点で、不正データが作成された経緯を調査する。）
 *  更新履歴    : Rev 23.2.2  V2A9-497 【保守対応】勤怠警告エラー検知メールに関して help-8895 by 西野
  ************************************************************************/
BEGIN
SET NoCount ON

/*------------------*/
/*  定  義          */
/*------------------*/
DECLARE @dateTimeNow datetime	
SET @dateTimeNow = GETDATE()                                     
DECLARE @datetimeFrom datetime = DATEADD(YEAR, -1, @dateTimeNow) --現在時刻から1年前

	/* ---------------------------------------- */  
	/* L_ﾒｰﾙＦへの登録対象情報取得              */
	/* ---------------------------------------- */
	DECLARE @numCount int = 0
	SELECT @numCount = COUNT(*)
	  FROM [aspit_kintai].[dbo].[B_勤怠実績F] WITH(NOLOCK)
	 WHERE LEN([年月日]) <> 10
	   AND [年月日] >= Convert(varchar, @datetimeFrom ,111)
       
	IF @@ERROR <> 0 GOTO Error_EndProc
	
	IF @numCount > 0
	BEGIN
		--トランザクション
		BEGIN TRANSACTION	

		/* ---------------------------------------- */  
		/* L_ﾒｰﾙＦへの登録処理                      */
		/* ---------------------------------------- */  
		INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
		VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', 0,  '～勤怠実績不正データメール送信異常終了 ～', 0)

		IF @@ERROR <> 0 GOTO Error_Rollback

		INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
		VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', 1,  'B_勤怠実績F.年月日 ' + FORMAT(@datetimeFrom, 'yyyy/MM/dd') + ' 以降に日付不正データが存在します。', 0)

		IF @@ERROR <> 0 GOTO Error_Rollback

		INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
		VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', 99999,  '不正データを退避してください。', 0)

		IF @@ERROR <> 0 GOTO Error_Rollback

		--コミット
		COMMIT TRANSACTION
	
	END
    RETURN 0
Error_Rollback:
	--ロールバック
	BEGIN
		ROLLBACK TRANSACTION
	END
Error_EndProc:
    RETURN 99
END
GO
