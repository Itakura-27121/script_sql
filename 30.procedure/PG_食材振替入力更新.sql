if exists (select * from dbo.sysobjects where id = object_id(N'[PG_食材振替入力更新]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PG_食材振替入力更新
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE PG_食材振替入力更新
     @intKigyouCd int                       /* 企業CD */
    ,@intSakiTenpoCd int                    /* 振替先店舗CD */
    ,@intSakiBumonCd int                    /* 振替先部門CD */
    ,@intMotoTenpoCd int                    /* 振替元店舗CD */
    ,@intMotoBumonCd int                    /* 振替元部門CD */
    ,@vcrFurikaebi varchar(10)              /* 振替日 */
    ,@intFurikaeKbn int                     /* 振替区分 */
    ,@vcrProcID varchar(6)                  /* ﾌﾟﾛｸﾞﾗﾑID */
    ,@vcrSessionID varchar(20)              /* ｾｯｼｮﾝID */
    ,@vcrSysDate varchar(19)                /* 作成日時 */
    ,@vcrUserID varchar(8)                  /* ﾕｰｻﾞID */
    ,@vcrUpdate varchar(19)                 /* 更新日付 */
    ,@vcrErrDescription varchar(7) OUTPUT   /* エラー内容 */
                                    
AS    
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: PG_食材振替入力更新
//  版数　　: 001
//  機能概要: 振替F、在庫Fの更新
//  引数　　: @intKigyouCd int           : 企業CD
//  　　　　: @intSakiTenpoCd int        : 振替先店舗CD
//  　　　　: @intSakiBumonCd int        : 振替先部門CD
//  　　　　: @intMotoTenpoCd int        : 振替元店舗CD
//  　　　　: @intMotoBumonCd int        : 振替元部門CD
//  　　　　: @vcrFurikaebi varchar(10)  : 振替日
//  　　　　: @vcrNouhinbi varchar(10)   : 納品日
//  　　　　: @intFurikaeKbn int         : 振替区分
//  　　　　: @vcrProcID varchar(6)      : ﾌﾟﾛｸﾞﾗﾑID
//  　　　　: @vcrSessionID varchar(20)  : ｾｯｼｮﾝID
//  　　　　: @vcrSysDate varchar(19)    : 作成日時
//  　　　　: @vcrProcID varchar(6)      : プログラムID
//  戻り値　:
//  備考　　:
//  更新履歴: 2002/02/28    Rev 1.0.0 by 田代
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       */
/*------------------*/

/* カーソル定義 */
DECLARE csrFurikaeNyuuryoku CURSOR FOR
    SELECT
         企業食材CD
        ,納品日    
        ,発注日
        ,発注数量
        ,振替数量
        ,振替金額
        ,振替単価
        ,伝票発行区分
        ,本部最終仕入単価
    FROM
        WG_食材振替入力
    WHERE
        SESSIONID = @vcrSessionID
        AND 作成日時 = @vcrSysDate
        AND 処理区分 <> 0

DECLARE @vcrSyokuzaiCd varchar(13)              /* 企業食材CD */
DECLARE @vcrNouhinbi varchar(10)                /* 納品日 */
DECLARE @vcrHattyuubi varchar(10)               /* 発注日 */
DECLARE @vcrHattyuuSuu money                    /* 発注数量 */
DECLARE @mnyMaeFurikaeSuu money                 /* 変更前振替数量 */
DECLARE @mnyFurikaeSuu money                    /* 振替数量 */
DECLARE @mnyMaeFurikaeKingaku money             /* 変更前振替金額 */
DECLARE @mnyFurikaeKingaku money                /* 振替金額 */
DECLARE @mnyFurikaeTanka money                  /* 振替単価 */
DECLARE @intDenpyouHakkouKbn int                /* 伝票発行区分 */
DECLARE @mnyHonbuTanka money                    /* 本部最終仕入単価 */

DECLARE @intKessanbi int                        /* 決算日 */
DECLARE @intGetsudoFlg int                      /* 月度ﾌﾗｸﾞ */

DECLARE @intSakiTenpoKbn int                    /* 振替先店舗区分 */
DECLARE @intMotoTenpoKbn int                    /* 振替元店舗区分 */
DECLARE @intFurikaePtn int                      /* 振替パターン */

DECLARE @mnyFurikaeSuu_Sa money                 /* 振替数量 */
DECLARE @mnyFurikaeKingaku_Sa money             /* 振替金額 */

DECLARE @vcrDefaultNengetsu varchar(7)          /* 既定年月 */
DECLARE @vcrNengetsu varchar(7)                 /* 年月 */
DECLARE @vcrSaishinTanaoroshibi  varchar(10)    /* 最新棚卸日 */
DECLARE @vcrTaisyouTsuki_Saishin varchar(10)    /* 処理対象月最新棚卸日 */
DECLARE @vcrFurikaeGetsudo varchar(7)           /* 振替月度 */
DECLARE @intTsukiKbn int                        /* 月区分 (0:当月,1:翌月) */
DECLARE @vcrGetsudoHanni_From varchar(10)       /* 月度範囲(From) */
DECLARE @vcrGetsudoHanni_To varchar(10)         /* 月度範囲(TO) */

DECLARE @intWork int                            /* ワーク */
DECLARE @vcrWork varchar(10)                    /* ワーク */

/*------------------*/
/*       処理       */
/*------------------*/

BEGIN TRANSACTION   /* トランザクション */

/* M_企業より決算日を取得 */
SET @intKessanbi = 1
SELECT
     @intKessanbi = 決算日
    ,@intGetsudoFlg = 月度ﾌﾗｸﾞ
FROM
    M_企業
WHERE
    企業CD = @intKigyouCd

/* 在庫締年月を取得 */
SELECT
    @vcrDefaultNengetsu = 締年月
FROM
    M_在庫ｺﾝﾄﾛｰﾙ
WHERE
    企業CD = @intKigyouCd

IF @vcrDefaultNengetsu IS NULL OR @vcrDefaultNengetsu = ''
    /* 在庫締年月が存在しない場合はシステム日付-1ヶ月度を使用する */
    SET @vcrDefaultNengetsu = dbo.fn_GetGetsudo(REPLACE(CONVERT(varchar(10),DateAdd(m,-1,GETDATE())
        ,120),'-','/'),@intKessanbi,@intGetsudoFlg)
ELSE
    /* 在庫締年月が存在する場合は在庫締年月+1ヶ月を使用する */
    SET @vcrDefaultNengetsu = REPLACE(CONVERT(varchar(7),DateAdd(m,1,CONVERT(datetime,@vcrDefaultNengetsu + '/01')),120),'-','/')


/* 店舗区分の取得 */
SELECT
    @intSakiTenpoKbn = 店舗区分
FROM
    M_店舗
WHERE
    企業CD = @intKigyouCd
    AND 店舗CD = @intSakiTenpoCd

SELECT
    @intMotoTenpoKbn = 店舗区分
FROM
    M_店舗
WHERE
    企業CD = @intKigyouCd
    AND 店舗CD = @intMotoTenpoCd

/* 振替パターンの設定 */
IF (@intSakiTenpoKbn = 0 AND @intMotoTenpoKbn = 0)
   OR (@intSakiTenpoKbn <> 0 AND @intMotoTenpoKbn <> 0)
    SET @intFurikaePtn = 0        /* 店舗間、もしくは本部(配送部門）間の振替 */
ELSE
    IF @intSakiTenpoKbn = 0
        SET @intFurikaePtn = 1    /* 本部(配送部門）→ 店舗 */
    ELSE
        SET @intFurikaePtn = 2    /* 店舗 → 本部(配送部門） */

/* カーソルを開く */
OPEN csrFurikaeNyuuryoku

/* レコードデータの読込 */
FETCH NEXT FROM csrFurikaeNyuuryoku INTO
     @vcrSyokuzaiCd,@vcrNouhinbi,@vcrHattyuubi,@vcrHattyuuSuu
    ,@mnyFurikaeSuu,@mnyFurikaeKingaku,@mnyFurikaeTanka,@intDenpyouHakkouKbn,@mnyHonbuTanka

/* 振替月度の設定 */
SET @vcrFurikaeGetsudo = dbo.fn_GetGetsudo(@vcrFurikaebi,@intKessanbi,@intGetsudoFlg)

/* 件数分繰り返す */
WHILE @@FETCH_STATUS <> -1
BEGIN
    /* 振替ファイル存在チェック */
    SELECT
        @intWork = COUNT(*),
        @mnyMaeFurikaeSuu = ISNULL(SUM(振替数量),0),
        @mnyMaeFurikaeKingaku = ISNULL(SUM(振替金額),0)
    FROM
        G_振替F
    WHERE
        企業CD = @intKigyouCd
        AND 振替元店舗CD = @intMotoTenpoCd
        AND 振替元部門CD = @intMotoBumonCd
        AND 振替先店舗CD = @intSakiTenpoCd
        AND 振替先部門CD = @intSakiBumonCd
        AND 振替日 = @vcrFurikaebi
        AND 納品日 = @vcrNouhinbi
        AND 発注日 = @vcrHattyuubi
        AND 企業食材CD = @vcrSyokuzaiCd

    /* 重複チェック(GGF010から遷移) */
    IF (@intWork > 0) AND (@vcrProcID = 'GGF010')
    BEGIN
        /* ロールバック */
        ROLLBACK TRANSACTION
        RETURN -2
    END

    /* 振替ファイル更新 */
    IF @intWork = 0
    BEGIN   /* 存在しない */
        /* 登録 */
        IF @mnyFurikaeSuu <> 0
            INSERT INTO G_振替F(
                 企業CD
                ,振替元店舗CD
                ,振替元部門CD
                ,振替先店舗CD
                ,振替先部門CD
                ,振替日
                ,納品日
                ,振替区分
                ,企業食材CD
                ,確定日時
                ,伝票発行区分
                ,発注日
                ,発注数量
                ,振替数量
                ,振替金額
                ,振替単価
                ,ﾕｰｻﾞID
                ,更新日付
            )VALUES(
                 @intKigyouCd
                ,@intMotoTenpoCd
                ,@intMotoBumonCd
                ,@intSakiTenpoCd
                ,@intSakiBumonCd
                ,@vcrFurikaebi
                ,@vcrNouhinbi
                ,@intFurikaeKbn
                ,@vcrSyokuzaiCd
                ,@vcrUpdate
                ,@intDenpyouHakkouKbn
                ,@vcrHattyuubi
                ,@vcrHattyuuSuu
                ,@mnyFurikaeSuu
                ,@mnyFurikaeKingaku
                ,@mnyFurikaeTanka
                ,@vcrUserID
                ,@vcrUpdate
            )
    END
    ELSE
    BEGIN   /* 存在する */
        /* 更新 */
        UPDATE G_振替F
        SET
             振替数量 = @mnyFurikaeSuu
            ,振替金額 = @mnyFurikaeKingaku
            ,ﾕｰｻﾞID = @vcrUserID
            ,更新日付 = @vcrUpdate
        WHERE
            企業CD = @intKigyouCd
        AND 振替元店舗CD = @intMotoTenpoCd
        AND 振替元部門CD = @intMotoBumonCd
        AND 振替先店舗CD = @intSakiTenpoCd
        AND 振替先部門CD = @intSakiBumonCd
        AND 振替日 = @vcrFurikaebi
        AND 納品日 = @vcrNouhinbi
        AND 発注日 = @vcrHattyuubi
        AND 企業食材CD = @vcrSyokuzaiCd
    END

    /* 差分計算 */
    SET @mnyFurikaeSuu_Sa = @mnyFurikaeSuu - @mnyMaeFurikaeSuu
    SET @mnyFurikaeKingaku_Sa = @mnyFurikaeKingaku - @mnyMaeFurikaeKingaku

    /* 振替先 ********************************************************************/

    /* 最新棚卸日の取得 */
    SET @vcrSaishinTanaoroshibi = NULL
    SELECT
        @vcrSaishinTanaoroshibi = MAX(年月日)
    FROM
        G_棚卸F
    WHERE
        企業CD = @intKigyouCd
        AND 店舗CD = @intSakiTenpoCd
        AND 部門CD = @intSakiBumonCd
        AND 企業食材CD = @vcrSyokuzaiCd
    
    IF @vcrSaishinTanaoroshibi IS NULL
        SET @vcrSaishinTanaoroshibi =  '1900/01/01'

    /* 処理対象月最新棚卸日の取得 */
    SELECT
         @vcrGetsudoHanni_From = 開始日
        ,@vcrGetsudoHanni_To = 終了日
    FROM
        dbo.fn_GetGetsudoHanni(@vcrFurikaeGetsudo,@intKessanbi,@intGetsudoFlg)

    SET @vcrTaisyouTsuki_Saishin = NULL
    SELECT
        @vcrTaisyouTsuki_Saishin = MAX(年月日)
    FROM
        G_棚卸F
    WHERE
        企業CD = @intKigyouCd
        AND 店舗CD = @intSakiTenpoCd
        AND 部門CD = @intSakiBumonCd
        AND 企業食材CD = @vcrSyokuzaiCd
        AND 年月日 BETWEEN @vcrGetsudoHanni_From
        AND @vcrGetsudoHanni_To

    IF @vcrTaisyouTsuki_Saishin IS NULL
        SET @vcrTaisyouTsuki_Saishin =  '1900/01/01'

    /* 在庫ファイル存在チェック */
    SET @intWork = NULL
    SET @vcrNengetsu = NULL
    SELECT
         @intWork = 企業CD
        ,@vcrNengetsu = 年月
    FROM
        G_在庫F
    WHERE
        企業CD = @intKigyouCd
        AND 店舗CD = @intSakiTenpoCd
        AND 部門CD = @intSakiBumonCd
        AND 企業食材CD = @vcrSyokuzaiCd

    /* 月区分の設定 */
    IF @vcrNengetsu IS NULL
        SET @vcrNengetsu = @vcrDefaultNengetsu

    /* 更新可能年月か */
    IF (@vcrFurikaeGetsudo <> @vcrNengetsu) AND 
       (@vcrFurikaeGetsudo <> REPLACE(CONVERT(varchar(7),DATEADD(m,1,@vcrNengetsu + '/01'),120),'-','/'))
    BEGIN
        /* ロールバック */
        ROLLBACK TRANSACTION
        SET @vcrErrDescription = @vcrNengetsu
        RETURN -100
    END

    IF @vcrFurikaeGetsudo <= @vcrNengetsu
        SET @intTsukiKbn = 0   /* 当月 */
    ELSE
        SET @intTsukiKbn = 1   /* 翌月 */
    
    /* 在庫ファイル更新 */
    IF @intWork IS NULL
    BEGIN   /* 存在しない */
        /* 登録 */
        IF @mnyFurikaeSuu <> 0
        BEGIN
            INSERT INTO G_在庫F(
                 企業CD
                ,店舗CD
                ,部門CD
                ,企業食材CD
                ,年月
                ,現在庫数
                ,現在庫金額
                ,現移動平均単価
                ,当月本部移動入庫数
                ,当月本部移動入庫金額
                ,当月移動入庫数
                ,当月移動入庫金額
                ,当月移動出庫数
                ,当月移動出庫金額
                ,当月末最終仕入単価
                ,当月末本部最終仕入単価
                ,翌月本部移動入庫数
                ,翌月本部移動入庫金額
                ,翌月移動入庫数
                ,翌月移動入庫金額
                ,翌月移動出庫数
                ,翌月移動出庫金額
                ,翌月末最終仕入単価
                ,翌月末本部最終仕入単価
                ,ﾕｰｻﾞID
                ,更新日付
            )VALUES(
                 @intKigyouCd
                ,@intSakiTenpoCd
                ,@intSakiBumonCd
                ,@vcrSyokuzaiCd
                ,@vcrNengetsu
                ,@mnyFurikaeSuu
                ,@mnyFurikaeKingaku
                ,@mnyFurikaeTanka
                ,CASE
                    WHEN @intFurikaePtn = 1 AND @intTsukiKbn = 0 THEN @mnyFurikaeSuu
                    ELSE 0
                END
                 ,CASE
                    WHEN @intFurikaePtn = 1 AND @intTsukiKbn = 0 THEN @mnyFurikaeKingaku
                    ELSE 0
                END
                ,CASE
                    WHEN @intFurikaePtn = 0 AND @intTsukiKbn = 0 THEN @mnyFurikaeSuu
                    ELSE 0
                END
                 ,CASE
                    WHEN @intFurikaePtn = 0 AND @intTsukiKbn = 0 THEN @mnyFurikaeKingaku
                    ELSE 0
                END
                ,CASE
                    WHEN @intFurikaePtn = 2 AND @intTsukiKbn = 0 THEN -@mnyFurikaeSuu
                    ELSE 0
                END
                 ,CASE
                    WHEN @intFurikaePtn = 2 AND @intTsukiKbn = 0 THEN -@mnyFurikaeKingaku
                    ELSE 0
                END
                ,@mnyFurikaeTanka
                ,@mnyHonbuTanka
                ,CASE
                    WHEN @intFurikaePtn = 1 AND @intTsukiKbn = 1 THEN @mnyFurikaeSuu
                    ELSE 0
                END
                ,CASE
                    WHEN @intFurikaePtn = 1 AND @intTsukiKbn = 1 THEN @mnyFurikaeKingaku
                    ELSE 0
                END
                ,CASE
                    WHEN @intFurikaePtn = 0 AND @intTsukiKbn = 1 THEN @mnyFurikaeSuu
                    ELSE 0
                END
                 ,CASE
                    WHEN @intFurikaePtn = 0 AND @intTsukiKbn = 1 THEN @mnyFurikaeKingaku
                    ELSE 0
                END
                ,CASE
                    WHEN @intFurikaePtn = 2 AND @intTsukiKbn = 1 THEN -@mnyFurikaeSuu
                    ELSE 0
                END
                 ,CASE
                    WHEN @intFurikaePtn = 2 AND @intTsukiKbn = 1 THEN -@mnyFurikaeKingaku
                    ELSE 0
                END
                ,@mnyFurikaeTanka
                ,@mnyHonbuTanka
                ,@vcrUserID
                ,@vcrUpdate
            )
        END
    END
    ELSE
    BEGIN   /* 存在する */

        UPDATE G_在庫F
        SET
             現在庫数 =
            CASE
                WHEN @vcrFurikaebi > @vcrSaishinTanaoroshibi THEN 現在庫数 + @mnyFurikaeSuu_Sa
                ELSE 現在庫数
            END
            ,現在庫金額 =
            CASE
                WHEN @vcrFurikaebi > @vcrSaishinTanaoroshibi THEN 現在庫金額 + @mnyFurikaeKingaku_Sa
                ELSE 現在庫金額
            END
            ,当月本部移動入庫数 =
            CASE
                WHEN @intFurikaePtn = 1 AND @intTsukiKbn = 0 THEN 当月本部移動入庫数 + @mnyFurikaeSuu_Sa
                ELSE 当月本部移動入庫数
            END
            ,当月本部移動入庫金額 =
            CASE
                WHEN @intFurikaePtn = 1 AND @intTsukiKbn = 0 THEN 当月本部移動入庫金額 + @mnyFurikaeKingaku_Sa
                ELSE 当月本部移動入庫金額
            END
            ,当月移動入庫数 =
            CASE
                WHEN @intFurikaePtn = 0 AND @intTsukiKbn = 0 THEN 当月移動入庫数 + @mnyFurikaeSuu_Sa
                ELSE 当月移動入庫数
            END
            ,当月移動入庫金額 =
            CASE
                WHEN @intFurikaePtn = 0 AND @intTsukiKbn = 0 THEN 当月移動入庫金額 + @mnyFurikaeKingaku_Sa
                ELSE 当月移動入庫金額
            END
            ,当月移動出庫数 =
            CASE
                WHEN @intFurikaePtn = 2 AND @intTsukiKbn = 0 THEN 当月移動出庫数 - @mnyFurikaeSuu_Sa
                ELSE 当月移動出庫数
            END
            ,当月移動出庫金額 =
            CASE
                WHEN @intFurikaePtn = 2 AND @intTsukiKbn = 0 THEN 当月移動出庫金額 - @mnyFurikaeKingaku_Sa
                ELSE 当月移動出庫金額
            END
            ,当月棚卸出庫数 =
            CASE
                WHEN @vcrFurikaebi <= @vcrTaisyouTsuki_Saishin AND @intTsukiKbn = 0 THEN
                    当月棚卸出庫数 + @mnyFurikaeSuu_Sa
                ELSE 当月棚卸出庫数
            END
            ,当月棚卸出庫金額 =
            CASE
                WHEN @vcrFurikaebi <= @vcrTaisyouTsuki_Saishin AND @intTsukiKbn = 0 THEN
                    当月棚卸出庫金額 + @mnyFurikaeKingaku_Sa
                ELSE 当月棚卸出庫金額
            END
            ,翌月本部移動入庫数 =
            CASE
                WHEN @intFurikaePtn = 1 AND @intTsukiKbn = 1 THEN 翌月本部移動入庫数 + @mnyFurikaeSuu_Sa
                ELSE 翌月本部移動入庫数
            END
            ,翌月本部移動入庫金額 =
            CASE
                WHEN @intFurikaePtn = 1 AND @intTsukiKbn = 1 THEN 翌月本部移動入庫金額 + @mnyFurikaeKingaku_Sa
                ELSE 翌月本部移動入庫金額
            END
            ,翌月移動入庫数 =
            CASE
                WHEN @intFurikaePtn = 0 AND @intTsukiKbn = 1 THEN 翌月移動入庫数 + @mnyFurikaeSuu_Sa
                ELSE 翌月移動入庫数
            END
            ,翌月移動入庫金額 =
            CASE
                WHEN @intFurikaePtn = 0 AND @intTsukiKbn = 1 THEN 翌月移動入庫金額 + @mnyFurikaeKingaku_Sa
                ELSE 翌月移動入庫金額
            END
            ,翌月移動出庫数 =
            CASE
                WHEN @intFurikaePtn = 2 AND @intTsukiKbn = 1 THEN 翌月移動出庫数 - @mnyFurikaeSuu_Sa
                ELSE 翌月移動出庫数
            END
            ,翌月移動出庫金額 =
            CASE
                WHEN @intFurikaePtn = 2 AND @intTsukiKbn = 1 THEN 翌月移動出庫金額 - @mnyFurikaeKingaku_Sa
                ELSE 翌月移動出庫金額
            END
            ,翌月棚卸出庫数 =
            CASE
                WHEN (@intTsukiKbn = 0 AND @vcrTaisyouTsuki_Saishin < @vcrFurikaebi
                    AND @vcrFurikaebi <= @vcrSaishinTanaoroshibi)
                    OR (@intTsukiKbn = 1 AND @vcrFurikaebi <= @vcrTaisyouTsuki_Saishin) THEN
                    翌月棚卸出庫数 + @mnyFurikaeSuu_Sa
                ELSE 翌月棚卸出庫数
            END
            ,翌月棚卸出庫金額 =
            CASE
                WHEN (@intTsukiKbn = 0 AND @vcrTaisyouTsuki_Saishin < @vcrFurikaebi
                    AND @vcrFurikaebi <= @vcrSaishinTanaoroshibi)
                    OR (@intTsukiKbn = 1 AND @vcrFurikaebi <= @vcrTaisyouTsuki_Saishin) THEN
                    翌月棚卸出庫金額 + @mnyFurikaeKingaku_Sa
                ELSE 翌月棚卸出庫金額
            END
            ,ﾕｰｻﾞID = @vcrUserID
            ,更新日付 = @vcrUpdate
        WHERE
            企業CD = @intKigyouCd
            AND 店舗CD = @intSakiTenpoCd
            AND 部門CD = @intSakiBumonCd
            AND 企業食材CD = @vcrSyokuzaiCd
    END

    /* 振替元 ********************************************************************/

    /* 最新棚卸日の取得 */
    SET @vcrSaishinTanaoroshibi = NULL
    SELECT
        @vcrSaishinTanaoroshibi = MAX(年月日)
    FROM
        G_棚卸F
    WHERE
        企業CD = @intKigyouCd
        AND 店舗CD = @intMotoTenpoCd
        AND 部門CD = @intMotoBumonCd
        AND 企業食材CD = @vcrSyokuzaiCd

    IF @vcrSaishinTanaoroshibi IS NULL
        SET @vcrSaishinTanaoroshibi =  '1900/01/01'

    /* 処理対象月最新棚卸日の取得 */
    SELECT
         @vcrGetsudoHanni_From = 開始日
        ,@vcrGetsudoHanni_To = 終了日
    FROM
        dbo.fn_GetGetsudoHanni(@vcrFurikaeGetsudo,@intKessanbi,@intGetsudoFlg)

    SET @vcrTaisyouTsuki_Saishin = NULL
    SELECT
        @vcrTaisyouTsuki_Saishin = MAX(年月日)
    FROM
        G_棚卸F
    WHERE
        企業CD = @intKigyouCd
        AND 店舗CD = @intMotoTenpoCd
        AND 部門CD = @intMotoBumonCd
        AND 企業食材CD = @vcrSyokuzaiCd
        AND 年月日 BETWEEN @vcrGetsudoHanni_From
        AND @vcrGetsudoHanni_To

    IF @vcrTaisyouTsuki_Saishin iS NULL
        SET @vcrTaisyouTsuki_Saishin = '1900/01/01'

    /* 在庫ファイル存在チェック */
    SET @intWork = NULL
    SET @vcrNengetsu = NULL
    SELECT
         @intWork = 企業CD
        ,@vcrNengetsu = 年月
    FROM
        G_在庫F
    WHERE
        企業CD = @intKigyouCd
        AND 店舗CD = @intMotoTenpoCd
        AND 部門CD = @intMotoBumonCd
        AND 企業食材CD = @vcrSyokuzaiCd

    /* 月区分の設定 */
    IF @vcrNengetsu IS NULL
        SET @vcrNengetsu = @vcrDefaultNengetsu
 
    /* 更新可能年月か */
    IF (@vcrFurikaeGetsudo <> @vcrNengetsu) AND 
       (@vcrFurikaeGetsudo <> REPLACE(CONVERT(varchar(7),DATEADD(m,1,@vcrNengetsu + '/01'),120),'-','/'))
    BEGIN
        /* ロールバック */
        ROLLBACK TRANSACTION
        SET @vcrErrDescription = @vcrNengetsu
        RETURN -100
    END

    IF @vcrFurikaeGetsudo <= @vcrNengetsu
        SET @intTsukiKbn = 0   /* 当月 */
    ELSE
        SET @intTsukiKbn = 1   /* 翌月 */

    /* 在庫ファイル更新 */
    IF @intWork IS NULL
    BEGIN   /* 存在しない */
        /* 登録 */
        IF @mnyFurikaeSuu <> 0
        BEGIN
            INSERT INTO G_在庫F(
                 企業CD
                ,店舗CD
                ,部門CD
                ,企業食材CD
                ,年月
                ,現在庫数
                ,現在庫金額
                ,現移動平均単価
                ,当月本部移動入庫数
                ,当月本部移動入庫金額
                ,当月移動出庫数
                ,当月移動出庫金額
                ,当月末最終仕入単価
                ,当月末本部最終仕入単価
                ,翌月本部移動入庫数
                ,翌月本部移動入庫金額
                ,翌月移動出庫数
                ,翌月移動出庫金額
                ,翌月末最終仕入単価
                ,翌月末本部最終仕入単価
                ,ﾕｰｻﾞID
                ,更新日付
            )VALUES(
                 @intKigyouCd
                ,@intMotoTenpoCd
                ,@intMotoBumonCd
                ,@vcrSyokuzaiCd
                ,@vcrNengetsu
                ,-@mnyFurikaeSuu
                ,-@mnyFurikaeKingaku
                ,@mnyFurikaeTanka
                ,CASE
                    WHEN @intFurikaePtn = 2 AND @intTsukiKbn = 0 THEN -@mnyFurikaeSuu
                    ELSE 0
                END
                 ,CASE
                    WHEN @intFurikaePtn = 2 AND @intTsukiKbn = 0 THEN -@mnyFurikaeKingaku
                    ELSE 0
                END
                ,CASE
                    WHEN @intFurikaePtn <> 2 AND @intTsukiKbn = 0 THEN @mnyFurikaeSuu
                    ELSE 0
                END
                 ,CASE
                    WHEN @intFurikaePtn <> 2 AND @intTsukiKbn = 0 THEN @mnyFurikaeKingaku
                    ELSE 0
                END
                ,@mnyFurikaeTanka
                ,@mnyHonbuTanka
                ,CASE
                    WHEN @intFurikaePtn = 2 AND @intTsukiKbn = 1 THEN -@mnyFurikaeSuu
                    ELSE 0
                END
                ,CASE
                    WHEN @intFurikaePtn = 2 AND @intTsukiKbn = 1 THEN -@mnyFurikaeKingaku
                    ELSE 0
                END
                ,CASE
                    WHEN @intFurikaePtn <> 2 AND @intTsukiKbn = 1 THEN @mnyFurikaeSuu
                    ELSE 0
                END
                ,CASE
                    WHEN @intFurikaePtn <> 2 AND @intTsukiKbn = 1 THEN @mnyFurikaeKingaku
                    ELSE 0
                END
                ,@mnyFurikaeTanka
                ,@mnyHonbuTanka
                ,@vcrUserID
                ,@vcrUpdate
            )
        END
    END
    ELSE
    BEGIN   /* 存在する */

        UPDATE G_在庫F
        SET
             現在庫数 =
            CASE
                WHEN @vcrFurikaebi > @vcrSaishinTanaoroshibi THEN 現在庫数 - @mnyFurikaeSuu_Sa
                ELSE 現在庫数
            END
            ,現在庫金額 =
            CASE
                WHEN @vcrFurikaebi > @vcrSaishinTanaoroshibi THEN 現在庫金額 - @mnyFurikaeKingaku_Sa
                ELSE 現在庫金額
            END
            ,当月本部移動入庫数 =
            CASE
                WHEN @intFurikaePtn = 2 AND @intTsukiKbn = 0 THEN 当月本部移動入庫数 - @mnyFurikaeSuu_Sa
                ELSE 当月本部移動入庫数
            END
            ,当月本部移動入庫金額 =
            CASE
                WHEN @intFurikaePtn = 2 AND @intTsukiKbn = 0 THEN 当月本部移動入庫金額 - @mnyFurikaeKingaku_Sa
                ELSE 当月本部移動入庫金額
            END
            ,当月移動出庫数 =
            CASE
                WHEN @intFurikaePtn <> 2 AND @intTsukiKbn = 0 THEN 当月移動出庫数 + @mnyFurikaeSuu_Sa
                ELSE 当月移動出庫数
            END
            ,当月移動出庫金額 =
            CASE
                WHEN @intFurikaePtn <> 2 AND @intTsukiKbn = 0 THEN 当月移動出庫金額 + @mnyFurikaeKingaku_Sa
                ELSE 当月移動出庫金額
            END
            ,当月棚卸出庫数 =
            CASE
                WHEN @vcrFurikaebi <= @vcrTaisyouTsuki_Saishin AND @intTsukiKbn = 0 THEN
                    当月棚卸出庫数 - @mnyFurikaeSuu_Sa
                ELSE 当月棚卸出庫数
            END
            ,当月棚卸出庫金額 =
            CASE
                WHEN @vcrFurikaebi <= @vcrTaisyouTsuki_Saishin AND @intTsukiKbn = 0 THEN
                    当月棚卸出庫金額 - @mnyFurikaeKingaku_Sa
                ELSE 当月棚卸出庫金額
            END
            ,翌月本部移動入庫数 =
            CASE
                WHEN @intFurikaePtn = 2 AND @intTsukiKbn = 1 THEN 翌月本部移動入庫数 - @mnyFurikaeSuu_Sa
                ELSE 翌月本部移動入庫数
            END
            ,翌月本部移動入庫金額 =
            CASE
                WHEN @intFurikaePtn = 2 AND @intTsukiKbn = 1 THEN 翌月本部移動入庫金額 - @mnyFurikaeKingaku_Sa
                ELSE 翌月本部移動入庫金額
            END
            ,翌月移動出庫数 =
            CASE
                WHEN @intFurikaePtn <> 2 AND @intTsukiKbn = 1 THEN 翌月移動出庫数 + @mnyFurikaeSuu_Sa
                ELSE 翌月移動出庫数
            END
            ,翌月移動出庫金額 =
            CASE
                WHEN @intFurikaePtn <> 2 AND @intTsukiKbn = 1 THEN 翌月移動出庫金額 + @mnyFurikaeKingaku_Sa
                ELSE 翌月移動出庫金額
            END
            ,翌月棚卸出庫数 =
            CASE
                WHEN (@intTsukiKbn = 0 AND @vcrTaisyouTsuki_Saishin < @vcrFurikaebi
                    AND @vcrFurikaebi <= @vcrSaishinTanaoroshibi)
                    OR (@intTsukiKbn = 1 AND @vcrFurikaebi <= @vcrTaisyouTsuki_Saishin) THEN
                    翌月棚卸出庫数 - @mnyFurikaeSuu_Sa
                ELSE 翌月棚卸出庫数
            END
            ,翌月棚卸出庫金額 =
            CASE
                WHEN (@intTsukiKbn = 0 AND @vcrTaisyouTsuki_Saishin < @vcrFurikaebi
                    AND @vcrFurikaebi <= @vcrSaishinTanaoroshibi)
                    OR (@intTsukiKbn = 1 AND @vcrFurikaebi <= @vcrTaisyouTsuki_Saishin) THEN
                    翌月棚卸出庫金額 - @mnyFurikaeKingaku_Sa
                ELSE 翌月棚卸出庫金額
            END
            ,ﾕｰｻﾞID = @vcrUserID
            ,更新日付 = @vcrUpdate
        WHERE
            企業CD = @intKigyouCd
            AND 店舗CD = @intMotoTenpoCd
            AND 部門CD = @intMotoBumonCd
            AND 企業食材CD = @vcrSyokuzaiCd
    END

    /* エラー時はロールバック */
    IF @@error <> 0 GOTO Error_RollBack

    /* レコードデータの読込 */
    FETCH NEXT FROM csrFurikaeNyuuryoku INTO
         @vcrSyokuzaiCd,@vcrNouhinbi,@vcrHattyuubi,@vcrHattyuuSuu
        ,@mnyFurikaeSuu,@mnyFurikaeKingaku,@mnyFurikaeTanka,@intDenpyouHakkouKbn,@mnyHonbuTanka
        
END

/* カーソルを閉じる */
Close csrFurikaeNyuuryoku

/* カーソルを削除 */
DEALLOCATE csrFurikaeNyuuryoku

COMMIT TRANSACTION      /* コミット */
RETURN 0

/* エラー時処理 */
Error_RollBack:
    ROLLBACK TRANSACTION    /* ロールバック */
    RETURN -1

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

