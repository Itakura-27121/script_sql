SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_配送変更_仕入先ｶﾚﾝﾀﾞ
GO


CREATE  TRIGGER TR_配送変更_仕入先ｶﾚﾝﾀﾞ
ON     M_仕入先ｶﾚﾝﾀﾞ
FOR INSERT,UPDATE,DELETE
AS
/************************************************************************
 *  オブジェクト: [TR_配送変更_仕入先ｶﾚﾝﾀﾞ]
 *  機能概要    : M_仕入先ｶﾚﾝﾀﾞ変更時にH_配送変更へ更新
 *  備考        : 
 *  更新履歴    : 2010/06/08   新規作成 by 土井
 *              : 2014/05/15   DELETEDのINSERT時にGROUP BYを追加 by 佐藤
 *              : Rev 24.9.2   V2A9-1115_配送確認カレンダーが検索できない件の対応 by 松本
 *              : Rev 24.10.10 V2A9-516 配送締め時間設定の簡素化について（s-1231） by 川村
 ************************************************************************/
    DECLARE @Shiire    int
    DECLARE @MinKigyo  int

    SET @Shiire = NULL
    SET @MinKigyo = NULL


    /* INSERTEDテーブルからデータ取得 */
    DECLARE INSERTED_CURSOR CURSOR FOR
    SELECT DISTINCT 仕入先CD, MIN(企業CD) OVER (PARTITION BY 仕入先CD) FROM INSERTED

    OPEN INSERTED_CURSOR
    FETCH NEXT FROM INSERTED_CURSOR INTO @Shiire, @MinKigyo
        WHILE @@FETCH_STATUS = 0
        BEGIN
            /* 企業CD=0が登録された場合、M_企業仕入先に紐づく企業CDを全て登録対象にする */
            IF @MinKigyo = 0
            BEGIN
                /* 仕入先CDで事前削除 */
                DELETE FROM H_配送変更F WHERE 仕入先CD = @Shiire

                /* M_企業仕入先を参照して企業CD、仕入先CDを登録 */
                INSERT INTO H_配送変更F (企業CD, 仕入先CD)
                SELECT 企業CD, 仕入先CD FROM M_企業仕入先 WHERE 仕入先CD = @Shiire
            END

            IF @MinKigyo > 0
            BEGIN
                /* 企業CD、仕入先CDで事前削除 */
                DELETE FROM H_配送変更F
                 WHERE EXISTS
                     ( SELECT * FROM INSERTED
                        WHERE INSERTED.企業CD   = H_配送変更F.企業CD
                          AND INSERTED.仕入先CD = H_配送変更F.仕入先CD
                          AND INSERTED.仕入先CD = @Shiire )

                /* 登録対象の企業CD、仕入先CDを登録 */
                INSERT INTO H_配送変更F (企業CD, 仕入先CD)
                SELECT DISTINCT 企業CD, 仕入先CD FROM INSERTED WHERE 仕入先CD = @Shiire
            END

            FETCH NEXT FROM INSERTED_CURSOR INTO @Shiire, @MinKigyo
        END
    CLOSE INSERTED_CURSOR
    DEALLOCATE INSERTED_CURSOR


    /* UPDATE時はINSERTEDで登録済みなのでDELETEDの分は処理しない */
    IF (SELECT COUNT(*) FROM INSERTED) = 0
    BEGIN
        /* DELETEDテーブルからデータ取得 */
        /* 日付がシステム日付の3年前の01/01以降のもののみ */
        DECLARE DELETED_CURSOR CURSOR FOR
        SELECT DISTINCT 仕入先CD, MIN(企業CD) OVER (PARTITION BY 仕入先CD) FROM DELETED
        WHERE 日付 >= FORMAT(DATEADD(YEAR, -3, GETDATE()), 'yyyy/01/01')

        OPEN DELETED_CURSOR
        FETCH NEXT FROM DELETED_CURSOR INTO @Shiire, @MinKigyo
            WHILE @@FETCH_STATUS = 0
            BEGIN
                /* 企業CD=0が登録された場合、M_企業仕入先に紐づく企業CDを全て登録対象にする */
                IF @MinKigyo = 0
                BEGIN
                    /* 仕入先CDで事前削除 */
                    DELETE FROM H_配送変更F WHERE 仕入先CD = @Shiire

                    /* M_企業仕入先を参照して企業CD、仕入先CDを登録 */
                    INSERT INTO H_配送変更F (企業CD, 仕入先CD)
                    SELECT 企業CD, 仕入先CD FROM M_企業仕入先 WHERE 仕入先CD = @Shiire
                END

                IF @MinKigyo > 0
                BEGIN
                    /* 企業CD、仕入先CDで事前削除 */
                    DELETE FROM H_配送変更F
                     WHERE EXISTS
                         ( SELECT * FROM DELETED
                            WHERE DELETED.企業CD   = H_配送変更F.企業CD
                              AND DELETED.仕入先CD = H_配送変更F.仕入先CD
                              AND DELETED.仕入先CD = @Shiire )

                    /* 登録対象の企業CD、仕入先CDを登録 */
                    INSERT INTO H_配送変更F (企業CD, 仕入先CD)
                    SELECT DISTINCT 企業CD, 仕入先CD FROM DELETED WHERE 仕入先CD = @Shiire
                END

                FETCH NEXT FROM DELETED_CURSOR INTO @Shiire, @MinKigyo
            END
        CLOSE DELETED_CURSOR
        DEALLOCATE DELETED_CURSOR
    END

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
