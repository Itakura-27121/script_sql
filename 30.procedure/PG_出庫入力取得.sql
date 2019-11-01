if exists (select * from dbo.sysobjects where id = object_id(N'[PG_出庫入力取得]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PG_出庫入力取得
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE PG_出庫入力取得
     @intKigyouCd int               /* 企業CD */
    ,@vcrSyukkobi varchar(10)       /* 出庫日 */
    ,@intTenpoCd int                /* 店舗CD */
    ,@intBumonCd int                /* 部門CD */
    ,@intHattyuuBunruiCd int        /* 発注分類CD */
    ,@intTourokuKbn int             /* 発注分類区分 */
    ,@intDaibunruiCd int            /* 大分類CD */
    ,@intTyuubunruiCd int           /* 中分類CD */
    ,@vcrSessionID varchar(20)      /* ｾｯｼｮﾝID */
    ,@vcrSysDate varchar(19)        /* 作成日時 */
    ,@intKensakuJyouken int         /* 検索条件 */
    ,@intKensakuJyouken2 int        /* 検索条件2 */
                               
AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: PG_出庫入力取得
//  版数　　: 001
//  機能概要: 出庫入力の対象データを取得
//  引数　　: @intKigyouCd int           : 企業CD
//  　　　　: @vcrSyukkobi varchar(10)   : 出庫日
//  　　　　: @intTenpoCd int            : 店舗CD
//  　　　　: @intBumonCd int            : 部門CD
//  　　　　: @intDaibunruiCd int        : 大分類CD
//  　　　　: @intTyuubunruiCd int       : 中分類CD
//  　　　　: @vcrSessionID varchar(20)  : ｾｯｼｮﾝID
//  　　　　: @vcrSysDate varchar(19)    : 作成日時
//  戻り値　:
//  備考　　:
//  更新履歴: 2002/02/15    Rev 1.0.0 by 田代
//          : 2009/04/20    Rev 9.4.20 半製品は対象外 by M.Iiduka
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       */
/*------------------*/

DECLARE @intKessanbi int                        /* 決算日 */
DECLARE @intGetsudoFlg int                      /* 月度フラグ */
DECLARE @vcrGetsudo varchar(7)                  /* 月度 */
DECLARE @intTankaKbn int                        /* 単価区分 */
DECLARE @vcrShime varchar(7)                    /* 締年月 */

/*------------------*/
/*       処理       */
/*------------------*/

    /* ワークテーブルからデータを削除 */
    DELETE FROM
        WG_出庫入力
    WHERE
        SESSIONID = @vcrSessionID

    /* 決算日の取得 */
    SELECT
         @intKessanbi = 決算日
        ,@intGetsudoFlg = 月度ﾌﾗｸﾞ
    FROM
        M_企業
    WHERE
        企業CD = @intKigyouCd

    /* 単価計算区分の取得 */
    SELECT
        @vcrShime = 締年月
        ,@intTankaKbn = 単価計算区分
    FROM
        M_在庫ｺﾝﾄﾛｰﾙ
    WHERE
        企業CD = @intKigyouCd

    /* 月度の算出 */
    SET @vcrGetsudo = dbo.fn_GetGetsudo(@vcrSyukkobi,@intKessanbi,@intGetsudoFlg)

    /* ワークテーブルにデータ追加 */
    INSERT INTO WG_出庫入力 (
         SESSIONID
        ,作成日時
        ,処理区分
        ,大分類CD
        ,中分類CD
        ,企業食材CD
        ,企業食材名称
        ,年月
        ,単位名称
        ,出庫数量
        ,出庫金額
        ,出庫単価
        ,優先順位
        ,本部最終仕入単価
    )     SELECT
         @vcrSessionID
        ,@vcrSysDate
        ,CASE
            WHEN G_出庫F.出庫数量 IS NULL THEN 1
            ELSE 0
        END
        ,VM_企業店舗食材.大分類CD
        ,VM_企業店舗食材.中分類CD
        ,VM_企業店舗食材.企業食材CD
        ,VM_企業店舗食材.企業食材名称
        ,ISNULL(G_在庫F.年月,'')
        ,M_単位.単位名称
        ,ISNULL(G_出庫F.出庫数量,0)
        ,ISNULL(G_出庫F.出庫金額,0)
        ,CASE 
            WHEN @vcrShime >= @vcrGetsudo THEN ISNULL(G_在庫履歴F.単価,
                CASE
                    WHEN VM_企業店舗食材.新仕入先開始日 > @vcrSyukkobi
                         AND VM_企業店舗食材.新単価開始日 > @vcrSyukkobi THEN VM_企業店舗食材.店舗旧売価
                    WHEN VM_企業店舗食材.新仕入先開始日 > @vcrSyukkobi
                         AND VM_企業店舗食材.新単価開始日 <= @vcrSyukkobi THEN VM_企業店舗食材.店舗新売価
                    WHEN VM_企業店舗食材.新仕入先開始日 <= @vcrSyukkobi
                         AND VM_企業店舗食材.新新単価開始日 > @vcrSyukkobi THEN VM_企業店舗食材.新店舗旧売価
                    WHEN VM_企業店舗食材.新仕入先開始日 <= @vcrSyukkobi
                         AND VM_企業店舗食材.新新単価開始日 <= @vcrSyukkobi THEN VM_企業店舗食材.新店舗新売価
                END)
            ELSE ISNULL(G_出庫F.出庫単価,ISNULL(
                CASE
                    WHEN G_在庫F.年月 = @vcrGetsudo THEN G_在庫F.当月末最終仕入単価
                    ELSE G_在庫F.翌月末最終仕入単価
                END,
                CASE
                    WHEN VM_企業店舗食材.新仕入先開始日 > @vcrSyukkobi
                         AND VM_企業店舗食材.新単価開始日 > @vcrSyukkobi THEN VM_企業店舗食材.店舗旧売価
                    WHEN VM_企業店舗食材.新仕入先開始日 > @vcrSyukkobi
                         AND VM_企業店舗食材.新単価開始日 <= @vcrSyukkobi THEN VM_企業店舗食材.店舗新売価
                    WHEN VM_企業店舗食材.新仕入先開始日 <= @vcrSyukkobi
                         AND VM_企業店舗食材.新新単価開始日 > @vcrSyukkobi THEN VM_企業店舗食材.新店舗旧売価
                    WHEN VM_企業店舗食材.新仕入先開始日 <= @vcrSyukkobi
                         AND VM_企業店舗食材.新新単価開始日 <= @vcrSyukkobi THEN VM_企業店舗食材.新店舗新売価
                END))
        END as 単価
        ,ISNULL(VM_店舗ｵｰﾀﾞﾌﾞｯｸ.優先順位,9999)
        ,CASE
             WHEN VM_企業店舗食材.新仕入先開始日 > @vcrSyukkobi
                  AND VM_企業店舗食材.新単価開始日 > @vcrSyukkobi THEN VM_企業店舗食材.本部旧売価
             WHEN VM_企業店舗食材.新仕入先開始日 > @vcrSyukkobi
                  AND VM_企業店舗食材.新単価開始日 <= @vcrSyukkobi THEN VM_企業店舗食材.本部新売価
             WHEN VM_企業店舗食材.新仕入先開始日 <= @vcrSyukkobi
                  AND VM_企業店舗食材.新新単価開始日 > @vcrSyukkobi THEN VM_企業店舗食材.新本部旧売価
             WHEN VM_企業店舗食材.新仕入先開始日 <= @vcrSyukkobi
                  AND VM_企業店舗食材.新新単価開始日 <= @vcrSyukkobi THEN VM_企業店舗食材.新本部新売価
         END
    FROM ((((((((
        VM_企業店舗食材
        LEFT JOIN
        (SELECT 店舗CD,部門CD FROM M_部門 WHERE 企業CD = @intKigyouCd
        UNION SELECT 店舗CD,0 AS 部門CD FROM M_店舗 WHERE 企業CD = @intKigyouCd
        ) AS M_部門
        ON VM_企業店舗食材.店舗CD = M_部門.店舗CD)
        LEFT JOIN M_店舗
        ON (VM_企業店舗食材.企業CD = M_店舗.企業CD
        AND VM_企業店舗食材.店舗CD = M_店舗.店舗CD))
        LEFT JOIN M_中分類
        ON (VM_企業店舗食材.企業CD = M_中分類.企業CD
        AND VM_企業店舗食材.大分類CD = M_中分類.大分類CD
        AND VM_企業店舗食材.中分類CD = M_中分類.中分類CD))
        LEFT JOIN M_大分類
        ON (VM_企業店舗食材.企業CD = M_大分類.企業CD
        AND VM_企業店舗食材.大分類CD = M_大分類.大分類CD))
        LEFT JOIN M_単位
        ON CASE
            WHEN VM_企業店舗食材.新仕入先開始日 > @vcrSyukkobi THEN VM_企業店舗食材.単価単位
            ELSE VM_企業店舗食材.新単価単位
        END = M_単位.単位CD)
        LEFT JOIN (SELECT * FROM G_出庫F WHERE 出庫日 = @vcrSyukkobi AND 出庫区分 = 1) AS G_出庫F
        ON (VM_企業店舗食材.企業CD = G_出庫F.企業CD
        AND VM_企業店舗食材.店舗CD = G_出庫F.店舗CD
        AND M_部門.部門CD = G_出庫F.部門CD
        AND VM_企業店舗食材.企業食材CD = G_出庫F.企業食材CD))
        LEFT JOIN G_在庫F
        ON (VM_企業店舗食材.企業CD = G_在庫F.企業CD
        AND VM_企業店舗食材.店舗CD = G_在庫F.店舗CD
        AND M_部門.部門CD = G_在庫F.部門CD
        AND VM_企業店舗食材.企業食材CD = G_在庫F.企業食材CD))
        LEFT JOIN (SELECT 企業CD,店舗CD,部門CD,企業食材CD,
        CASE
            WHEN @intTankaKbn = 0 THEN 当月末最終仕入出庫単価
            ELSE 当月末月別総平均単価
        END as 単価
        FROM G_在庫履歴F WHERE 年月 = @vcrGetsudo)
        AS G_在庫履歴F
        ON (VM_企業店舗食材.企業CD = G_在庫履歴F.企業CD
        AND VM_企業店舗食材.店舗CD = G_在庫履歴F.店舗CD
        AND M_部門.部門CD = G_在庫履歴F.部門CD
        AND VM_企業店舗食材.企業食材CD = G_在庫履歴F.企業食材CD))
        LEFT JOIN VM_店舗ｵｰﾀﾞﾌﾞｯｸ
        ON (VM_企業店舗食材.企業CD = VM_店舗ｵｰﾀﾞﾌﾞｯｸ.企業CD
        AND VM_企業店舗食材.店舗CD = VM_店舗ｵｰﾀﾞﾌﾞｯｸ.店舗CD
        AND VM_企業店舗食材.企業食材CD = VM_店舗ｵｰﾀﾞﾌﾞｯｸ.食材CD)
   WHERE
        VM_企業店舗食材.企業CD = @intKigyouCd
        AND VM_企業店舗食材.店舗CD = @intTenpoCd
        AND M_部門.部門CD = @intBumonCd
        AND ((VM_店舗ｵｰﾀﾞﾌﾞｯｸ.発注分類CD = @intHattyuuBunruiCd
        AND VM_店舗ｵｰﾀﾞﾌﾞｯｸ.登録区分 = @intTourokuKbn)
        OR (VM_店舗ｵｰﾀﾞﾌﾞｯｸ.発注分類CD IS NULL AND @intHattyuuBunruiCd = 0))
        AND (VM_企業店舗食材.大分類CD = @intDaibunruiCd
        OR @intDaibunruiCd = -1)
        AND (VM_企業店舗食材.中分類CD = @intTyuubunruiCd
        OR @intTyuubunruiCd = -1)
        AND (((G_出庫F.出庫数量 IS NULL OR G_出庫F.出庫数量 = 0) AND @intKensakuJyouken2 = 0)
        OR (G_出庫F.出庫数量 <> 0 AND @intKensakuJyouken2 = 1) OR @intKensakuJyouken2 = 2)
        AND VM_企業店舗食材.半製品区分=0

    IF @@error <> 0
        RETURN @@error

    UPDATE
        WG_出庫入力
    SET
        出庫金額 = ROUND(出庫数量 * 出庫単価,0)
    WHERE
         SESSIONID = @vcrSessionID
         AND 作成日時  =@vcrSysDate

    IF @@error <> 0
        RETURN @@error

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

