
CREATE PROCEDURE [dbo].[PB_勤怠実績_人件費計算_未処理データメール送信_勤怠共通エラー]

AS
/************************************************************************
 *  オブジェクト: [PB_勤怠実績_人件費計算_再処理データメール送信_勤怠共通エラー]
 *  機能概要    : 前日までの人件費計算の再処理データを検知して、メールを送信する。
 *  引数        : 無し
 *  戻り値      : 0：正常終了、99：異常終了
 *  備考        : メールが届いた時点で、再処理データが作成された経緯を調査(実施時間以降に更新されていない事の確認)
 *              : 及び再々処理を実施する。
 *              : help-13287 の件でデッドロックが多数発生し人件費が更新されないという事象が発生したため
 *              : 緊急で検知する必要があるため特別対応のプログラム。
 *  更新履歴    : Rev 25.2.7 打刻からの勤怠共通実行で勤怠共通バッチでエラーとなった対象検知 (help-13287) by tamura
 *              : Rev 25 4.1 V2A9-1227 勤怠実績_人件費計算（Kintai2Batch）_未処理データ_メール送信自動処理 by toda
 ************************************************************************/
SET NoCount ON

BEGIN

/*------------------*/
/*  定  義          */
/*------------------*/
DECLARE @dateTimeNow datetime
SET @dateTimeNow = GETDATE()
DECLARE @dateTimeFrom datetime = DATEADD(day, -2, @dateTimeNow) --現在時刻から2日前
DECLARE @intShoriId        int                /* 処理ID */
DECLARE @intCount          int                /* カウント数(行番号) */
DECLARE @strMailAddress1   varchar(500)       /* ﾒｰﾙｱﾄﾞﾚｽ */
SET @strMailAddress1 = 'err-aspit@cosmicb.co.jp'
DECLARE @strMailAddress2   varchar(500)       /* ﾒｰﾙｱﾄﾞﾚｽ */
SET @strMailAddress2 = 'aspit_system.ml@f-aspit.com'

    /* ---------------------------------------- */
    /* 未処理データ対象情報取得                 */
    /* ---------------------------------------- */
    DECLARE csrMishoriData CURSOR FOR     
SELECT DISTINCT
    REPLACE(MAIN_TBL.AspitID, 'Kintai2BatchReboot_', '') 
FROM
    L_勤怠共通管理F MAIN_TBL WITH (NOLOCK) 
WHERE
    MAIN_TBL.作成日時 >= '@dateTimeFrom' 
    AND (処理結果 = 9 OR 処理結果 >= 30)
    AND MAIN_TBL.AspitID LIKE ('Kintai2BatchReboot_%') 
    AND NOT EXISTS ( 
        SELECT
            * 
        FROM
            L_勤怠共通管理F A_TBL WITH (NOLOCK)
        WHERE
            A_TBL.作成日時 >= '@dateTimeFrom'
            AND NOT (処理結果 = 9 OR 処理結果 >= 30)
            AND MAIN_TBL.AspitID = CONCAT('Kintai2BatchReboot_', REPLACE(A_TBL.AspitID, 'Kintai2BatchReboot_', ''))) 
    /* カーソルのオープン */
    OPEN csrMishoriData

    /* レコードデータの読込み */
    FETCH NEXT FROM csrMishoriData 
        INTO @intShoriId
    
    --対象データがある場合のみ処理 
    IF @@FETCH_STATUS <> -1 
    BEGIN
        --トランザクション
        BEGIN TRANSACTION

        /* ---------------------------------------- */
        /* L_ﾒｰﾙＦへの登録処理                      */
        /* ---------------------------------------- */
        INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
        VALUES ('ZZZ999', @strMailAddress1, 0,  '～勤怠実績_人件費計算(Kintai2Batch)_未処理データ_メール送信～', 0)
              ,('ZZZ999', @strMailAddress2, 0,  '～勤怠実績_人件費計算(Kintai2Batch)_未処理データ_メール送信～', 0)

        IF @@ERROR <> 0 GOTO Error_Rollback

        INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
        VALUES ('ZZZ999', @strMailAddress1, 1,  '以下のL_勤怠共通管理F.処理IDのデータが未処理となってます。', 0)
              ,('ZZZ999', @strMailAddress2, 1,  '以下のL_勤怠共通管理F.処理IDのデータが未処理となってます。', 0)

        IF @@ERROR <> 0 GOTO Error_Rollback

        /* 行番号を設定 */
        SET @intCount = 2

        /* 取得件数分繰り返す */
        WHILE @@FETCH_STATUS <> -1 
        BEGIN

            INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
            VALUES ('ZZZ999', @strMailAddress1, @intCount, '・' + Convert(varchar,@intShoriId) , 0)
                  ,('ZZZ999', @strMailAddress2, @intCount, '・' + Convert(varchar,@intShoriId) , 0)

            IF @@ERROR <> 0 GOTO Error_Rollback

            /* 次レコードデータの読込 */
            FETCH NEXT FROM csrMishoriData INTO
                @intShoriId

            SET @intCount = @intCount + 1

        END
        
        INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
        VALUES ('ZZZ999', @strMailAddress1, 99998,  '調査手順：L_勤怠共通管理Fの作成日時、AspitIDと同じWB_勤怠実績ﾃﾞｰﾀ更新Fのデータを参照し、', 0)
              ,('ZZZ999', @strMailAddress2, 99998,  '調査手順：L_勤怠共通管理Fの作成日時、AspitIDと同じWB_勤怠実績ﾃﾞｰﾀ更新Fのデータを参照し、', 0)

        IF @@ERROR <> 0 GOTO Error_Rollback

        INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
        VALUES ('ZZZ999', @strMailAddress1, 99999,  '未処理となっている企業CD・社員CD・年月日のデータを確認してください', 0)
              ,('ZZZ999', @strMailAddress2, 99999,  '未処理となっている企業CD・社員CD・年月日のデータを確認してください', 0)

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


