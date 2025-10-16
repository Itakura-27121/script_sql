
CREATE PROCEDURE [dbo].[PB_勤怠再計算未処理検知メール送信]

AS
/************************************************************************
 *  オブジェクト: [PB_勤怠再計算未処理検知メール送信]
 *  機能概要    : 再計算未処理を検知して、メールを送信する。
 *  引数        : 無し
 *  戻り値      : 0：正常終了、99：異常終了
 *  備考        : メールが届いた時点で、再処理データが作成された経緯を調査
 *              : 再計算バッチ（勤怠共通処理）とタイムレコーダーの打刻が同時に動いた場合
 *              : 打刻情報を再計算バッチの情報で上書きして打刻情報が消失するのを防ぐ対応をhelp-14636 で行った
 *              : 打刻情報の登録を優先させて再計算バッチの処理をストップするためその未処理を検知する
 *  更新履歴    : Rev 25.10.15  V2A9-1271打刻消失検知対応 (help-14636) by tamura
 ************************************************************************/
SET NoCount ON

BEGIN

/*------------------*/
/*  定  義          */
/*------------------*/
DECLARE @dateTimeNow datetime
SET @dateTimeNow = GETDATE()
DECLARE @dateTimeFrom datetime = DATEADD(day, -1, @dateTimeNow) --現在時刻から1日前
DECLARE @intKigyoCode        int                /* 企業CD */
DECLARE @intCount          int                /* カウント数(行番号) */
DECLARE @strMailAddress1   varchar(500)       /* ﾒｰﾙｱﾄﾞﾚｽ */
SET @strMailAddress1 = 'err-aspit@cosmicb.co.jp'
DECLARE @strMailAddress2   varchar(500)       /* ﾒｰﾙｱﾄﾞﾚｽ */
SET @strMailAddress2 = 'aspit_system.ml@f-aspit.com'

    /* ---------------------------------------- */
    /* 未処理データ対象情報取得                 */
    /* ---------------------------------------- */
    DECLARE csrMishoriData CURSOR FOR     
SELECT DISTINCT 企業CD
FROM
    B_要勤怠再計算対象F WITH (NOLOCK) 
WHERE
    更新日付 >= @dateTimeFrom 
    
    /* カーソルのオープン */
    OPEN csrMishoriData

    /* レコードデータの読込み */
    FETCH NEXT FROM csrMishoriData 
        INTO @intKigyoCode
    
    --対象データがある場合のみ処理 
    IF @@FETCH_STATUS <> -1 
    BEGIN
        --トランザクション
        BEGIN TRANSACTION

        /* ---------------------------------------- */
        /* L_ﾒｰﾙＦへの登録処理                      */
        /* ---------------------------------------- */
        INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
        VALUES ('ZZZ901', @strMailAddress1, 0,  '～勤怠再計算未処理検知メール送信～', 0)
              ,('ZZZ901', @strMailAddress2, 0,  '～勤怠再計算未処理検知メール送信～', 0)

        IF @@ERROR <> 0 GOTO Error_Rollback

        INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
        VALUES ('ZZZ901', @strMailAddress1, 1,  '再計算対象のデータが未処理となってます。', 0)
              ,('ZZZ901', @strMailAddress2, 1,  '再計算対象のデータが未処理となってます。', 0)

        IF @@ERROR <> 0 GOTO Error_Rollback
        
        INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
        VALUES ('ZZZ901', @strMailAddress1, 99998,  '調査手順：B_要勤怠再計算対象Fのデータを参照し、', 0)
              ,('ZZZ901', @strMailAddress2, 99998,  '調査手順：B_要勤怠再計算対象Fのデータを参照し、', 0)

        IF @@ERROR <> 0 GOTO Error_Rollback

        INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
        VALUES ('ZZZ901', @strMailAddress1, 99999,  '未処理となっている企業CD・社員CDのデータを確認してください', 0)
              ,('ZZZ901', @strMailAddress2, 99999,  '未処理となっている企業CD・社員CDのデータを確認してください', 0)

        IF @@ERROR <> 0 GOTO Error_Rollback

        --コミット
        COMMIT TRANSACTION
    
    END
    
    /* カーソルを閉じる */
    Close csrMishoriData

    /* カーソルを削除 */
    DEALLOCATE csrMishoriData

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


