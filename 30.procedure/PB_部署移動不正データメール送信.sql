IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[PB_部署移動不正データメール送信]') AND OBJECTPROPERTY(id, N'IsProcedure') = 1)
    DROP PROCEDURE [dbo].[PB_部署移動不正データメール送信]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[PB_部署移動不正データメール送信]

AS
/************************************************************************
 *  オブジェクト: [PB_部署移動不正データメール送信]
 *  機能概要    : 部署移動が不正にできた場合検知メールを送信する
 *  引数        : 無し
 *  戻り値      : 0：正常終了、99：異常終了
 *  備考        : 経緯:タイムレコーダー(自店舗)での打刻で部署が存在するにも関わらず、他部署のデータができてしまう
 *              : 2023/12/19時点で原因不明の為、不正データができた場合はメールにて検知および対象データをアスピットへ連絡する
 *  更新履歴    : Rev 23.12.19 V2A9-997 【保守対応】部署移動打刻実績の不正データ検知対応 help-10715 by 西野
 ************************************************************************/
BEGIN
SET NoCount ON
       
/*------------------*/
/*  定  義          */
/*------------------*/
DECLARE @dateTimeNow datetime	
SET @dateTimeNow = GETDATE()                                     
DECLARE @datetimeFrom datetime = DATEADD(MONTH, -3, @dateTimeNow) --現在時刻から3ヶ月前
DECLARE @updateFrom   datetime = DATEADD(DAY, -1, @dateTimeNow)   --更新があった分を抽出する

	/* ---------------------------------------- */  
	/* L_ﾒｰﾙＦへの登録対象情報取得              */
	/* ---------------------------------------- */
	DECLARE @numCount int = 0
	SELECT @numCount = COUNT(*)
	FROM
	    [B_勤怠実績F] WITH(NOLOCK)
	WHERE
	    --打刻情報がある
	    (
	        [打刻出勤時間] <> ''
	    OR  [打刻退勤時間] <> '' 
	    OR  [打刻休憩1開始時間] <> ''  OR [打刻休憩1終了時間] <> ''
	    OR  [打刻休憩2開始時間] <> ''  OR [打刻休憩2終了時間] <> ''
	    OR  [打刻休憩3開始時間] <> ''  OR [打刻休憩3終了時間] <> ''
	    )  
	--部署移動の実績がある
	AND EXISTS(
	        SELECT
	            *
	        FROM
	            [B_応援実績F] WITH(NOLOCK)
	        WHERE
	            [B_応援実績F].[企業CD] = [B_勤怠実績F].[企業CD]
	        AND [B_応援実績F].[社員CD] = [B_勤怠実績F].[社員CD]
	        AND [B_応援実績F].[年月日] = [B_勤怠実績F].[年月日]
	        AND [B_応援実績F].[店舗CD] = [B_勤怠実績F].[店舗CD]
	        AND [B_応援実績F].[部署CD] <> [B_勤怠実績F].[部署CD]
	        AND (
	            [打刻出勤時間] <> ''
	        OR  [打刻退勤時間] <> '' )
	    )
	--部署移動区分=1(利用しない)
	AND EXISTS(
	        SELECT
	            *
	        FROM
	            [VM_ﾀｲﾑﾚｺｰﾀﾞｰ] WITH(NOLOCK)
	        WHERE
	            [VM_ﾀｲﾑﾚｺｰﾀﾞｰ].[企業CD] = [B_勤怠実績F].[企業CD]
	        AND [VM_ﾀｲﾑﾚｺｰﾀﾞｰ].[店舗CD] = [B_勤怠実績F].[店舗CD]
	        AND [VM_ﾀｲﾑﾚｺｰﾀﾞｰ].[部署移動区分] = 1
	    )
	--部署マスタは登録がある(けされていない)
	AND EXISTS(
	        SELECT
	            [M_部署].[企業CD],
	            [M_部署].[部署CD],
	            [TMP_店舗別勤怠基本].[店舗CD]
	        FROM
	            [M_部署] WITH(NOLOCK)
	            LEFT JOIN
	                [TMP_店舗別勤怠基本] WITH(NOLOCK)
	            ON  [TMP_店舗別勤怠基本].[企業CD] = [B_勤怠実績F].[企業CD]
	            AND [TMP_店舗別勤怠基本].[店舗CD] = [B_勤怠実績F].[店舗CD]
	            LEFT JOIN
	                [M_店舗部署設定] WITH(NOLOCK)
	            ON  [M_店舗部署設定].[企業CD] = [B_勤怠実績F].[企業CD]
	            AND [M_店舗部署設定].[店舗CD] = [B_勤怠実績F].[店舗CD]
	            AND [M_店舗部署設定].[部署CD] = [M_部署].[部署CD]
	        WHERE
	            (
	                ISNULL([TMP_店舗別勤怠基本].[部署管理単位], 0) = 0
	            OR  [M_店舗部署設定].[部署表示順] IS NOT NULL
	            )
	        AND [M_部署].[企業CD] = [B_勤怠実績F].[企業CD]
	        AND [M_部署].[部署CD] = [B_勤怠実績F].[部署CD]
	        AND [TMP_店舗別勤怠基本].[店舗CD] = [B_勤怠実績F].[店舗CD]
	    )
	AND [年月日]   >= CONVERT(varchar, @datetimeFrom ,111)
	AND [更新日付] >= (REPLACE(CONVERT(varchar,@updateFrom,(120)),'-','/'))
       
	IF @@ERROR <> 0 GOTO Error_EndProc
	
	IF @numCount > 0
	BEGIN
		--トランザクション
		BEGIN TRANSACTION	

		/* ---------------------------------------- */  
		/* L_ﾒｰﾙＦへの登録処理                      */
		/* ---------------------------------------- */  
		INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
		VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', 0,  '～部署移動不正データ検知メール送信異常終了 ～', 0)

		IF @@ERROR <> 0 GOTO Error_Rollback

		INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
		VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', 1,  'B_勤怠実績F.年月日 ' + FORMAT(@datetimeFrom, 'yyyy/MM/dd') + ' 以降に部署移動の不正データが存在します。', 0)

		IF @@ERROR <> 0 GOTO Error_Rollback

		INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
		VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', 99999,  '部署移動データを確認してください。', 0)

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
