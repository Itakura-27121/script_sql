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
 ************************************************************************/
DECLARE @Kigyo    int
DECLARE @Siire    int
DECLARE @varDate    varchar(10)
DECLARE @varSysDate    varchar(19)        /* ｼｽﾃﾑ日付 */

    SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')        /* SYSTEM日付取得 */
    SET @Kigyo = Null
    SET @Siire = Null
    SET @varDate = Null

    /* INSERTEDテーブルからデータ取得 */
    SELECT @Kigyo = 企業CD, @Siire = 仕入先CD FROM INSERTED
    IF @Kigyo IS Not Null
        BEGIN
            IF (@Kigyo = 0)
                BEGIN
                    /* 仕入先に関連する企業分Delete-Insert */
                    DELETE FROM H_配送変更F
                    WHERE 仕入先CD = @Siire
                    INSERT INTO H_配送変更F(企業CD,仕入先CD)
                    SELECT 企業CD, 仕入先CD FROM M_企業仕入先
                    WHERE 仕入先CD = @Siire
                END
            IF (@Kigyo <> 0)
                BEGIN
                    /* 企業固定でDelete-Insert */
                    DELETE FROM H_配送変更F
                    WHERE 企業CD = @Kigyo AND 仕入先CD = @Siire
                    INSERT INTO H_配送変更F(企業CD,仕入先CD)
                    SELECT 企業CD,仕入先CD
                    FROM INSERTED
                END
        END
    
    ELSE
        BEGIN
            /* DELETEDテーブルからデータ取得 */
            /* 企業CDが非NULLで、日付がシステム日付の3年前の01/01以降のもののみ */
            SELECT
                  @Kigyo = 企業CD
                , @Siire = 仕入先CD
            FROM DELETED
            WHERE 企業CD >= 0
              AND 日付 >= FORMAT(DATEADD(YEAR, -3, GETDATE()), 'yyyy/01/01')
            IF (@Kigyo = 0)
                BEGIN
                    /* 仕入先に関連する企業分Delete-Insert */
                    DELETE FROM H_配送変更F
                    WHERE 仕入先CD = @Siire
                    INSERT INTO H_配送変更F(企業CD,仕入先CD)
                    SELECT 企業CD, 仕入先CD FROM M_企業仕入先
                    WHERE 仕入先CD = @Siire
                END
            IF (@Kigyo <> 0)
                BEGIN
                    /* 企業固定でDelete-Insert */
                    DELETE FROM H_配送変更F
                    WHERE 企業CD = @Kigyo AND 仕入先CD = @Siire
                    INSERT INTO H_配送変更F(企業CD,仕入先CD)
                    SELECT 企業CD,仕入先CD
                    FROM DELETED
                    GROUP BY 企業CD,仕入先CD
                END
        END


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
