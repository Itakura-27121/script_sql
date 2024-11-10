IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[PB_勤怠実績_人件費計算_未処理データメール送信]') AND OBJECTPROPERTY(id, N'IsProcedure') = 1)
    DROP PROCEDURE [dbo].[PB_勤怠実績_人件費計算_未処理データメール送信]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[PB_勤怠実績_人件費計算_未処理データメール送信]

AS
/************************************************************************
 *  オブジェクト: [PB_勤怠実績_人件費計算_未処理データメール送信]
 *  機能概要    : 前日までの人件費計算の未処理データを検知して、メールを送信する。
 *  引数        : 無し
 *  戻り値      : 0：正常終了、99：異常終了
 *  備考        : メールが届いた時点で、未処理データが作成された経緯を調査(実施時間以降に更新されていない事の確認)
 *              : 及び再処理を実施する。
 *  更新履歴    : Rev 24.6.27  help-11789 勤怠入力のエラー検索について by 白水
 *              : Rev 24.8.26  help-11789 勤怠入力のエラー検索について 宛先追加 by 白水 
 *              : Rev 24.11.10 ステータス < 3 検知対象に変更 (s-1317) by tamura
 ************************************************************************/
SET NoCount ON

BEGIN

/*------------------*/
/*  定  義          */
/*------------------*/
DECLARE @dateTimeNow datetime
SET @dateTimeNow = GETDATE()
DECLARE @datetimeFrom datetime = DATEADD(day, -1, @dateTimeNow) --現在時刻から1日前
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
        MAIN_TBL.処理ID
    FROM L_勤怠共通管理F MAIN_TBL WITH(NOLOCK)
    INNER JOIN WB_勤怠実績ﾃﾞｰﾀ更新F MAIN_WORK WITH(NOLOCK)
    ON MAIN_WORK.作成日時 = MAIN_TBL.作成日時
    AND MAIN_WORK.AspitID  = MAIN_TBL.AspitID
    WHERE 処理ID IN (
     SELECT Convert(Numeric, Replace(コマンド, 'C:\SRC\BATCH\Kintai2Batch\Kintai2Batch.exe ', '')) 処理ID
     FROM Z_バッチ起動サービス管理 WITH(NOLOCK)
     WHERE ステータス < 3
     AND Convert(varchar, 実行日時 ,111) = Convert(varchar, @datetimeFrom ,111)
     AND コマンド     LIKE 'C:\SRC\BATCH\Kintai2Batch\Kintai2Batch.exe %'
    )
    AND NOT EXISTS (
     SELECT * FROM L_勤怠共通管理F SUB_TBL WITH(NOLOCK)
     INNER JOIN WB_勤怠実績ﾃﾞｰﾀ更新F SUB_WORK WITH(NOLOCK)
     ON SUB_WORK.作成日時 = SUB_TBL.作成日時
     AND SUB_WORK.AspitID  = SUB_TBL.AspitID
     WHERE SUB_WORK.作成日時 > MAIN_WORK.作成日時
     AND SUB_WORK.企業CD   = MAIN_WORK.企業CD
     AND SUB_WORK.社員CD   = MAIN_WORK.社員CD
     AND SUB_WORK.年月日   = MAIN_WORK.年月日
    )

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
