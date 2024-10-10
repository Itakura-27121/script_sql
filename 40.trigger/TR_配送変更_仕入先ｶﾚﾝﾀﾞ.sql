SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_配送変更_仕入先ｶﾚﾝﾀﾞ
GO


CREATE  TRIGGER TR_配送変更_仕入先ｶﾚﾝﾀﾞ
ON  M_仕入先ｶﾚﾝﾀﾞ
FOR INSERT,UPDATE,DELETE
AS
/************************************************************************
 *  オブジェクト: [TR_配送変更_仕入先ｶﾚﾝﾀﾞ]
 *  機能概要    : M_仕入先ｶﾚﾝﾀﾞ変更時にH_配送変更へ更新
 *  備考        : 
 *  更新履歴    : 2010/06/08   新規作成 by 土井
 *              : 2014/05/15   DELETEDのINSERT時にGROUP BYを追加 by 佐藤
 *              : Rev 24.9.2   V2A9-1115_配送確認カレンダーが検索できない件の対応 by 松本
 *              : Rev 24.10.10 V2A9-516 配送締め時間設定の簡素化について（s-1231）by 川村
 ************************************************************************/
    DECLARE @Kigyo     int
    DECLARE @Shiire    int

    SET @Kigyo  = NULL
    SET @Shiire = NULL
    
    /* INSERTEDテーブルからデータ取得 */
    DECLARE INSERTED_CURSOR CURSOR FOR
    SELECT 企業CD, 仕入先CD FROM INSERTED
    
    /* DELETEDテーブルからデータ取得 */
    /* 企業CDが非NULLで、日付がシステム日付の3年前の01/01以降のもののみ */
    DECLARE DELETED_CURSOR CURSOR FOR
    SELECT 企業CD, 仕入先CD FROM DELETED
    WHERE 企業CD >= 0
    AND 日付 >= FORMAT(DATEADD(YEAR, -3, GETDATE()), 'yyyy/01/01')
    

    OPEN INSERTED_CURSOR
    FETCH NEXT FROM INSERTED_CURSOR INTO @Kigyo, @Shiire
        WHILE @@FETCH_STATUS = 0
        BEGIN
            IF @Kigyo = 0
                BEGIN
                    /* 仕入先に関連する企業分Delete-Insert */
                    DELETE FROM H_配送変更F
                    WHERE 仕入先CD = @Shiire
                    
                    INSERT INTO H_配送変更F(企業CD,仕入先CD)
                    SELECT 企業CD, 仕入先CD FROM M_企業仕入先
                    WHERE 仕入先CD = @Shiire
                END

            IF @Kigyo <> 0
                BEGIN
                    /* 企業固定でDelete-Insert */
                    DELETE FROM H_配送変更F
                    WHERE 企業CD = @Kigyo
                    AND 仕入先CD = @Shiire

                    INSERT INTO H_配送変更F (企業CD,仕入先CD) VALUES (@Kigyo,@Shiire)
                END

            FETCH NEXT FROM INSERTED_CURSOR INTO @Kigyo, @Shiire
        END
    CLOSE INSERTED_CURSOR
    DEALLOCATE INSERTED_CURSOR


    OPEN DELETED_CURSOR
    FETCH NEXT FROM DELETED_CURSOR INTO @Kigyo, @Shiire
        WHILE @@FETCH_STATUS = 0
        BEGIN
            IF (@Kigyo = 0)
                BEGIN
                    /* 仕入先に関連する企業分Delete-Insert */
                    DELETE FROM H_配送変更F
                    WHERE 仕入先CD = @Shiire

                    INSERT INTO H_配送変更F(企業CD,仕入先CD)
                    SELECT 企業CD, 仕入先CD FROM M_企業仕入先
                    WHERE 仕入先CD = @Shiire
                END

            IF (@Kigyo <> 0)
                BEGIN
                    /* 企業固定でDelete-Insert */
                    DELETE FROM H_配送変更F
                    WHERE 企業CD = @Kigyo
                    AND 仕入先CD = @Shiire

                    INSERT INTO H_配送変更F (企業CD,仕入先CD) VALUES (@Kigyo, @Shiire)
                END

            FETCH NEXT FROM DELETED_CURSOR INTO @Kigyo, @Shiire
        END
    CLOSE DELETED_CURSOR
    DEALLOCATE DELETED_CURSOR

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
