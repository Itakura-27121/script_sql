if exists (select * from dbo.sysobjects where id = object_id(N'[PG_食材振替入力取得]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PG_食材振替入力取得
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE PG_食材振替入力取得
     @intKigyouCd int               /* 企業CD */
    ,@intSakiTenpoCd int            /* 振替先店舗CD */
    ,@intSakiBumonCd int            /* 振替先部門CD */
    ,@intMotoTenpoCd int            /* 振替元店舗CD */
    ,@intMotoBumonCd int            /* 振替元部門CD */
    ,@vcrFurikaebi varchar(10)      /* 振替日 */
    ,@vcrNouhinbi varchar(10)       /* 納品日 */
    ,@intFurikaeKbn int             /* 振替区分 */
    ,@vcrSessionID varchar(20)      /* ｾｯｼｮﾝID */
    ,@vcrSysDate varchar(19)        /* 作成日時 */
    ,@vcrProcID varchar(6)          /* プログラムID */
                                    
AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: PG_食材振替入力取得
//  版数　　: 001
//  機能概要: 振替入力の対象データを取得
//  引数　　: @intKigyouCd int           : 企業CD
//  　　　　: @intSakiTenpoCd int        : 振替先店舗CD
//  　　　　: @intSakiBumonCd int        : 振替先部門CD
//  　　　　: @intMotoTenpoCd int        : 振替元店舗CD
//  　　　　: @intMotoBumonCd int        : 振替元部門CD
//  　　　　: @vcrFurikaebi varchar(10)  : 振替日
//  　　　　: @vcrNouhinbi varchar(10)   : 納品日
//  　　　　: @intFurikaeKbn int         : 振替区分
//  　　　　: @vcrSessionID varchar(20)  : ｾｯｼｮﾝID
//  　　　　: @vcrSysDate varchar(19)    : 作成日時
//  　　　　: @vcrProcID varchar(6)      : プログラムID
//  戻り値　:
//  備考　　:
//  更新履歴: 2002/02/15    Rev 1.0.0 by 田代
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       */
/*------------------*/

DECLARE @vcrGetsudo varchar(7)        /* 月度 */
DECLARE @intKessanbi int              /* 決算日 */
DECLARE @intGetsudoFlg int            /* 月度ﾌﾗｸﾞ */

/*------------------*/
/*       処理       */
/*------------------*/

    /* M_企業よりデータを取得 */
    SELECT
         @intKessanbi = 決算日
        ,@intGetsudoFlg = 月度ﾌﾗｸﾞ
    FROM
        M_企業
    WHERE
        企業CD = @intKigyouCd
    
    /* 月度の取得 */
    SET @vcrGetsudo = dbo.fn_GetGetsudo(@vcrFurikaebi,@intKessanbi,@intGetsudoFlg)

    /* ワークテーブルからデータを削除 */
    DELETE FROM
        WG_食材振替入力
    WHERE
        SESSIONID = @vcrSessionID

    /* ワークテーブルにデータ追加 */
    IF @vcrProcID = 'GGF010'
    BEGIN
        /* H_発注Fより取得 */
        INSERT INTO WG_食材振替入力 (
             SESSIONID
            ,作成日時
            ,処理区分
            ,振替日
            ,納品日
            ,発注日
            ,企業食材CD
            ,企業食材名称
            ,単位名称
            ,発注数量
            ,振替数量
            ,振替金額
            ,振替単価
            ,伝票発行区分
            ,本部最終仕入単価
        ) SELECT
             @vcrSessionID
            ,@vcrSysDate
            ,1
            ,''
            ,@vcrNouhinbi
            ,H_発注F.発注日
            ,H_発注F.企業食材CD
            ,VM_企業店舗食材.企業食材名称
            ,M_単位.単位名称
            ,H_発注F.発注数量
            ,ROUND(H_発注F.発注数量 * VM_企業店舗食材.本部入数,3)
            ,ROUND(H_発注F.発注数量 * VM_企業店舗食材.本部入数 * 
                 CASE 
                     WHEN VM_企業店舗食材.振替単価 = 0 THEN
                         CASE
                             WHEN VM_企業店舗食材.新仕入先開始日 > @vcrFurikaebi
                                  AND VM_企業店舗食材.新単価開始日 > @vcrFurikaebi THEN VM_企業店舗食材.店舗旧売価
                             WHEN VM_企業店舗食材.新仕入先開始日 > @vcrFurikaebi
                                  AND VM_企業店舗食材.新単価開始日 <= @vcrFurikaebi THEN VM_企業店舗食材.店舗新売価
                             WHEN VM_企業店舗食材.新仕入先開始日 <= @vcrFurikaebi
                                  AND VM_企業店舗食材.新新単価開始日 > @vcrFurikaebi THEN VM_企業店舗食材.新店舗旧売価
                             WHEN VM_企業店舗食材.新仕入先開始日 <= @vcrFurikaebi
                                  AND VM_企業店舗食材.新新単価開始日 <= @vcrFurikaebi THEN VM_企業店舗食材.新店舗新売価
                         END
                     ELSE VM_企業店舗食材.振替単価
                 END
             ,0)
            ,CASE 
                 WHEN VM_企業店舗食材.振替単価 = 0 THEN
                     CASE
                         WHEN VM_企業店舗食材.新仕入先開始日 > @vcrFurikaebi
                              AND VM_企業店舗食材.新単価開始日 > @vcrFurikaebi THEN VM_企業店舗食材.店舗旧売価
                         WHEN VM_企業店舗食材.新仕入先開始日 > @vcrFurikaebi
                              AND VM_企業店舗食材.新単価開始日 <= @vcrFurikaebi THEN VM_企業店舗食材.店舗新売価
                         WHEN VM_企業店舗食材.新仕入先開始日 <= @vcrFurikaebi
                              AND VM_企業店舗食材.新新単価開始日 > @vcrFurikaebi THEN VM_企業店舗食材.新店舗旧売価
                         WHEN VM_企業店舗食材.新仕入先開始日 <= @vcrFurikaebi
                              AND VM_企業店舗食材.新新単価開始日 <= @vcrFurikaebi THEN VM_企業店舗食材.新店舗新売価
                     END
                ELSE VM_企業店舗食材.振替単価
             END
            ,H_発注F.伝票発行区分
            ,CASE 
                 WHEN VM_企業店舗食材.振替単価 = 0 THEN
                     CASE
                         WHEN VM_企業店舗食材.新仕入先開始日 > @vcrFurikaebi
                              AND VM_企業店舗食材.新単価開始日 > @vcrFurikaebi THEN VM_企業店舗食材.本部旧売価
                         WHEN VM_企業店舗食材.新仕入先開始日 > @vcrFurikaebi
                              AND VM_企業店舗食材.新単価開始日 <= @vcrFurikaebi THEN VM_企業店舗食材.本部新売価
                         WHEN VM_企業店舗食材.新仕入先開始日 <= @vcrFurikaebi
                              AND VM_企業店舗食材.新新単価開始日 > @vcrFurikaebi THEN VM_企業店舗食材.新本部旧売価
                         WHEN VM_企業店舗食材.新仕入先開始日 <= @vcrFurikaebi
                              AND VM_企業店舗食材.新新単価開始日 <= @vcrFurikaebi THEN VM_企業店舗食材.新本部新売価
                     END
                 ELSE VM_企業店舗食材.振替単価
             END
        FROM (((
            H_発注F
            INNER JOIN VM_企業店舗食材
            ON (H_発注F.企業CD = VM_企業店舗食材.企業CD
            AND H_発注F.店舗CD = VM_企業店舗食材.店舗CD
            AND H_発注F.企業食材CD = VM_企業店舗食材.企業食材CD))
            LEFT JOIN G_在庫F
            ON (H_発注F.企業CD = G_在庫F.企業CD
            AND H_発注F.店舗CD = G_在庫F.店舗CD
            AND H_発注F.部門CD = G_在庫F.部門CD
            AND H_発注F.企業食材CD = G_在庫F.企業食材CD))
            LEFT JOIN G_振替F
            ON (H_発注F.企業CD = G_振替F.企業CD
            AND H_発注F.納品日 = G_振替F.納品日
            AND H_発注F.発注日 = G_振替F.発注日
            AND H_発注F.店舗CD = G_振替F.振替先店舗CD
            AND H_発注F.部門CD = G_振替F.振替先部門CD
            AND H_発注F.本部配送部門CD = G_振替F.振替元店舗CD
            AND H_発注F.企業食材CD = G_振替F.企業食材CD))
            LEFT JOIN M_単位
            ON CASE
                WHEN VM_企業店舗食材.新仕入先開始日 > @vcrFurikaebi THEN VM_企業店舗食材.単価単位
                ELSE VM_企業店舗食材.新単価単位
            END = M_単位.単位CD
        WHERE
            H_発注F.企業CD = @intKigyouCd
            AND H_発注F.店舗CD = @intSakiTenpoCd
            AND H_発注F.部門CD = @intSakiBumonCd
            AND H_発注F.本部配送部門CD = @intMotoTenpoCd
            AND H_発注F.納品日 = @vcrNouhinbi
            AND H_発注F.発注数量 > 0
            AND VM_企業店舗食材.本部入数 > 0
            AND G_振替F.企業CD IS NULL
            AND G_振替F.納品日 IS NULL
            AND G_振替F.発注日 IS NULL
            AND G_振替F.振替先店舗CD IS NULL
            AND G_振替F.振替先部門CD IS NULL
            AND G_振替F.振替元店舗CD IS NULL
            AND G_振替F.企業食材CD IS NULL
    END
    ELSE
    BEGIN
        /* G_振替Fより取得 */
        INSERT INTO WG_食材振替入力 (
             SESSIONID
            ,作成日時
            ,処理区分
            ,振替日
            ,納品日
            ,発注日
            ,企業食材CD
            ,企業食材名称
            ,単位名称
            ,発注数量
            ,振替数量
            ,振替金額
            ,振替単価
            ,伝票発行区分
            ,本部最終仕入単価
       ) SELECT
             @vcrSessionID
            ,@vcrSysDate
            ,CASE
                WHEN G_振替F.振替数量 IS NULL THEN 1
                ELSE 0
            END
            ,G_振替F.振替日
            ,G_振替F.納品日
            ,G_振替F.発注日
            ,G_振替F.企業食材CD
            ,VM_企業店舗食材.企業食材名称
            ,M_単位.単位名称
            ,0
            ,G_振替F.振替数量
            ,G_振替F.振替金額
            ,G_振替F.振替単価
            ,0
            ,CASE
                  WHEN VM_企業店舗食材.新仕入先開始日 > @vcrFurikaebi
                       AND VM_企業店舗食材.新単価開始日 > @vcrFurikaebi THEN VM_企業店舗食材.本部旧売価
                  WHEN VM_企業店舗食材.新仕入先開始日 > @vcrFurikaebi
                       AND VM_企業店舗食材.新単価開始日 <= @vcrFurikaebi THEN VM_企業店舗食材.本部新売価
                  WHEN VM_企業店舗食材.新仕入先開始日 <= @vcrFurikaebi
                       AND VM_企業店舗食材.新新単価開始日 > @vcrFurikaebi THEN VM_企業店舗食材.新本部旧売価
                  WHEN VM_企業店舗食材.新仕入先開始日 <= @vcrFurikaebi
                       AND VM_企業店舗食材.新新単価開始日 <= @vcrFurikaebi THEN VM_企業店舗食材.新本部新売価
             END
        FROM ((
            G_振替F
            INNER JOIN VM_企業店舗食材
            ON (G_振替F.企業CD = VM_企業店舗食材.企業CD
            AND G_振替F.振替元店舗CD = VM_企業店舗食材.店舗CD
            AND G_振替F.企業食材CD = VM_企業店舗食材.企業食材CD))
            LEFT JOIN G_在庫F
            ON (G_振替F.企業CD = G_在庫F.企業CD
            AND G_振替F.振替元店舗CD = G_在庫F.店舗CD
            AND G_振替F.振替元部門CD = G_在庫F.部門CD
            AND G_振替F.企業食材CD = G_在庫F.企業食材CD))
            LEFT JOIN M_単位
            ON CASE
                WHEN @intFurikaeKbn = 0 THEN VM_企業店舗食材.本部在庫単位
                ELSE 
                    CASE
                        WHEN VM_企業店舗食材.新仕入先開始日 > @vcrFurikaebi THEN VM_企業店舗食材.単価単位
                        ELSE VM_企業店舗食材.新単価単位
                    END
            END = M_単位.単位CD
        WHERE
            G_振替F.企業CD = @intKigyouCd
            AND G_振替F.振替先店舗CD = @intSakiTenpoCd
            AND G_振替F.振替先部門CD = @intSakiBumonCd
            AND G_振替F.振替元店舗CD = @intMotoTenpoCd
            AND G_振替F.振替元部門CD = @intMotoBumonCd
            AND G_振替F.振替日 = @vcrFurikaebi
            AND G_振替F.振替区分 = @intFurikaeKbn
    END
        
    IF @@error <> 0
        RETURN @@error

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

