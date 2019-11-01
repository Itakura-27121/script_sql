if exists (select * from dbo.sysobjects where id = object_id(N'[PG_出庫入力更新]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PG_出庫入力更新
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE PG_出庫入力更新
     @intKigyouCd int              /* 企業CD */
    ,@vcrSyukkobi varchar(10)      /* 出庫日 */
    ,@intTenpoCd int               /* 店舗CD */
    ,@intBumonCd int               /* 部門CD */
    ,@vcrSessionID varchar(20)     /* ｾｯｼｮﾝID */
    ,@vcrSysDate varchar(19)       /* 作成日時 */
    ,@vcrUserID varchar(8)         /* ﾕｰｻﾞID */
    ,@vcrUpdate varchar(19)        /* 更新日付 */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: PG_出庫入力更新
//  版数　　: 001
//  機能概要: 出庫F、在庫Fの更新
//  引数　　: @intKigyouCd int             企業CD
//  　　　　: @vcrSyukkobi varchar(10)     出庫日
//  　　　　: @intTenpoCd int              店舗CD
//  　　　　: @intBumonCd int              部門CD
//  　　　　: @vcrSessionID varchar(20)    ｾｯｼｮﾝID
//  　　　　: @vcrSysDate varchar(19)      作成日時
//  戻り値　:
//  備考　　:
//  更新履歴: 2002/02/15    Rev 1.0.0 by 田代
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       */
/*------------------*/

/* カーソル定義 */
DECLARE csrSyukkoNyuuryoku CURSOR FOR
    SELECT
         企業食材CD
        ,出庫数量
        ,出庫金額
        ,出庫単価
        ,本部最終仕入単価
    FROM
        WG_出庫入力
    WHERE
        SESSIONID = @vcrSessionID
        AND 作成日時 = @vcrSysDate
        AND 処理区分 = 1

DECLARE @vcrSyokuzaiCd varchar(13)              /* 企業食材CD */
DECLARE @mnyMaeSyukkoSuu money                  /* 変更前出庫数量 */
DECLARE @mnySyukkoSuu money                     /* 出庫数量 */
DECLARE @mnyMaeSyukkoKingaku money              /* 変更前出庫金額 */
DECLARE @mnySyukkoKingaku money                 /* 出庫金額 */
DECLARE @mnySyukkoTanka money                   /* 出庫単価 */
DECLARE @mnyHonbuTanka money                    /* 本部最終仕入単価 */
DECLARE @intKessanbi int                        /* 決算日 */
DECLARE @intGetsudoFlg int                      /* 月度ﾌﾗｸﾞ */

DECLARE @vcrNengetsu varchar(7)                 /* 年月 */
DECLARE @vcrDefaultNengetsu varchar(7)          /* 既定年月 */
DECLARE @vcrSaishinTanaoroshibi  varchar(10)    /* 最新棚卸日 */
DECLARE @vcrTaisyouTsuki_Saishin varchar(10)    /* 処理対象月最新棚卸日 */
DECLARE @vcrSyukkoGetsudo varchar(7)            /* 出庫月度 */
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

/* 出庫月度の設定 */
SET @vcrSyukkoGetsudo = dbo.fn_GetGetsudo(@vcrSyukkobi,@intKessanbi,@intGetsudoFlg)

/* カーソルを開く */
OPEN csrSyukkoNyuuryoku

/* レコードデータの読込 */
FETCH NEXT FROM csrSyukkoNyuuryoku INTO
    @vcrSyokuzaiCd,@mnySyukkoSuu
    ,@mnySyukkoKingaku,@mnySyukkoTanka,@mnyHonbuTanka

/* 件数分繰り返す */
WHILE @@FETCH_STATUS <> -1
BEGIN

    /* 出庫ファイル存在チェック */
    SELECT
        @intWork = COUNT(*)
	   ,@mnyMaeSyukkoSuu = SUM(出庫数量)
	   ,@mnyMaeSyukkoKingaku = SUM(出庫金額)
    FROM
        G_出庫F
    WHERE
        企業CD = @intKigyouCd
        AND 店舗CD = @intTenpoCd
        AND 部門CD = @intBumonCd
        AND 出庫日 = @vcrSyukkobi
        AND 企業食材CD = @vcrSyokuzaiCd
        AND 出庫区分 = 1
        AND ﾒﾆｭｰCD = 0

    /* 棚卸ファイル更新 */
    IF @intWork = 0
    BEGIN   /* 存在しない */
		/* 変更前出庫数量、変更前出庫金額に0をセット*/
		SET @mnyMaeSyukkoSuu = 0
		SET @mnyMaeSyukkoKingaku = 0

        /* 登録 */
        IF @mnySyukkoSuu <> 0
            INSERT INTO G_出庫F(
                 企業CD
                ,店舗CD
                ,部門CD
                ,出庫日
                ,出庫区分
                ,ﾒﾆｭｰCD
                ,企業食材CD
                ,出庫数量
                ,出庫金額
                ,出庫単価
                ,ﾕｰｻﾞID
                ,更新日付
            )VALUES(
                 @intKigyouCd
                ,@intTenpoCd
                ,@intBumonCd
                ,@vcrSyukkobi
                ,1
                ,0
                ,@vcrSyokuzaiCd
                ,@mnySyukkoSuu
                ,@mnySyukkoKingaku
                ,@mnySyukkoTanka
                ,@vcrUserID
                ,@vcrUpdate
            )
    END
    ELSE
    BEGIN   /* 存在する */
        /* 更新 */
        UPDATE G_出庫F
        SET
             出庫数量 = @mnySyukkoSuu
            ,出庫金額 = @mnySyukkoKingaku
            ,ﾕｰｻﾞID = @vcrUserID
            ,更新日付 = @vcrUpdate
        WHERE
            企業CD = @intKigyouCd
            AND 店舗CD = @intTenpoCd
            AND 部門CD = @intBumonCd
            AND 出庫日 = @vcrSyukkobi
            AND 企業食材CD = @vcrSyokuzaiCd
	        AND 出庫区分 = 1
	        AND ﾒﾆｭｰCD = 0
    END

    /* 最新棚卸日の取得 */
    SET @vcrSaishinTanaoroshibi = NULL
    SELECT
        @vcrSaishinTanaoroshibi = MAX(年月日)
    FROM
        G_棚卸F
    WHERE
        企業CD = @intKigyouCd
        AND 店舗CD = @intTenpoCd
        AND 部門CD = @intBumonCd
        AND 企業食材CD = @vcrSyokuzaiCd

    IF @vcrSaishinTanaoroshibi IS NULL
        SET @vcrSaishinTanaoroshibi = '1900/01/01'

    /* 処理対象月最新棚卸日の取得 */
    SELECT
         @vcrGetsudoHanni_From = 開始日
        ,@vcrGetsudoHanni_To = 終了日
    FROM
        dbo.fn_GetGetsudoHanni(@vcrSyukkoGetsudo,@intKessanbi,@intGetsudoFlg)

    SET @vcrTaisyouTsuki_Saishin = NULL
    SELECT
        @vcrTaisyouTsuki_Saishin = MAX(年月日)
    FROM
        G_棚卸F
    WHERE
        企業CD = @intKigyouCd
        AND 店舗CD = @intTenpoCd
        AND 部門CD = @intBumonCd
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
        AND 店舗CD = @intTenpoCd
        AND 部門CD = @intBumonCd
        AND 企業食材CD = @vcrSyokuzaiCd

    /* 月区分の設定 */
    IF @vcrNengetsu IS NULL
        SET @vcrNengetsu = @vcrDefaultNengetsu

    IF @vcrSyukkoGetsudo <= @vcrNengetsu
        SET @intTsukiKbn = 0   /* 当月 */
    ELSE
        SET @intTsukiKbn = 1   /* 翌月 */

    /* 在庫ファイル更新 */
    IF @intWork IS NULL
    BEGIN   /* 存在しない */
        /* 登録 */
        IF @mnySyukkoSuu <> 0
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
                ,当月入力出庫数
                ,当月入力出庫金額
                ,当月末最終仕入単価
                ,当月末本部最終仕入単価
                ,翌月入力出庫数
                ,翌月入力出庫金額
                ,翌月末最終仕入単価
                ,翌月末本部最終仕入単価
                ,ﾕｰｻﾞID
                ,更新日付
            )VALUES(
                 @intKigyouCd
                ,@intTenpoCd
                ,@intBumonCd
                ,@vcrSyokuzaiCd
                ,@vcrNengetsu
                ,-@mnySyukkoSuu
                ,-@mnySyukkoKingaku
                ,@mnySyukkoTanka
                ,CASE
                    WHEN @intTsukiKbn = 0 THEN @mnySyukkoSuu
                    ELSE 0
                END
                ,CASE
                    WHEN @intTsukiKbn = 0 THEN @mnySyukkoKingaku
                    ELSE 0
                END
                ,@mnySyukkoTanka
                ,@mnyHonbuTanka
                ,CASE
                    WHEN @intTsukiKbn = 1 THEN @mnySyukkoSuu
                    ELSE 0
                END
                ,CASE
                    WHEN @intTsukiKbn = 1 THEN @mnySyukkoKingaku
                    ELSE 0
                END
                ,@mnySyukkoTanka
                ,@mnyHonbuTanka
                ,@vcrUserID
                ,@vcrUpdate
            )
        END
    END
    ELSE
    BEGIN   /* 存在する */
        SET @mnySyukkoSuu = @mnySyukkoSuu - @mnyMaeSyukkoSuu
        SET @mnySyukkoKingaku = @mnySyukkoKingaku - @mnyMaeSyukkoKingaku

        UPDATE G_在庫F
        SET
             現在庫数 =
            CASE
                WHEN @vcrSyukkobi > @vcrSaishinTanaoroshibi THEN 現在庫数 - @mnySyukkoSuu
                ELSE 現在庫数
            END
            ,現在庫金額 =
            CASE
                WHEN @vcrSyukkobi > @vcrSaishinTanaoroshibi THEN 現在庫金額 - @mnySyukkoKingaku
                ELSE 現在庫金額
            END
            ,当月入力出庫数 =
            CASE
                WHEN @intTsukiKbn = 0 THEN 当月入力出庫数 + @mnySyukkoSuu
                ELSE 当月入力出庫数
            END
            ,当月入力出庫金額 =
            CASE
                WHEN @intTsukiKbn = 0 THEN 当月入力出庫金額 + @mnySyukkoKingaku
                ELSE 当月入力出庫金額
            END
            ,当月棚卸出庫数 =
            CASE
                WHEN @vcrSyukkobi <= @vcrTaisyouTsuki_Saishin AND @intTsukiKbn = 0 THEN
                    当月棚卸出庫数 - @mnySyukkoSuu
                ELSE 当月棚卸出庫数
            END
            ,当月棚卸出庫金額 =
            CASE
                WHEN @vcrSyukkobi <= @vcrTaisyouTsuki_Saishin AND @intTsukiKbn = 0 THEN
                    当月棚卸出庫金額 - @mnySyukkoKingaku
                ELSE 当月棚卸出庫金額
            END
            ,翌月入力出庫数 =
            CASE
                WHEN @intTsukiKbn = 1 THEN 翌月入力出庫数 + @mnySyukkoSuu
                ELSE 翌月入力出庫数
            END
            ,翌月入力出庫金額 =
            CASE
                WHEN @intTsukiKbn = 1 THEN 翌月入力出庫金額 + @mnySyukkoKingaku
                ELSE 翌月入力出庫金額
            END
            ,翌月棚卸出庫数 =
            CASE
                WHEN (@intTsukiKbn = 0 AND @vcrTaisyouTsuki_Saishin < @vcrSyukkobi
                    AND @vcrSyukkobi <= @vcrSaishinTanaoroshibi)
                    OR (@intTsukiKbn = 1 AND @vcrSyukkobi <= @vcrTaisyouTsuki_Saishin) THEN
                    翌月棚卸出庫数 - @mnySyukkoSuu
                ELSE 翌月棚卸出庫数
            END
            ,翌月棚卸出庫金額 =
            CASE
                WHEN (@intTsukiKbn = 0 AND @vcrTaisyouTsuki_Saishin < @vcrSyukkobi
                    AND @vcrSyukkobi <= @vcrSaishinTanaoroshibi)
                    OR (@intTsukiKbn = 1 AND @vcrSyukkobi <= @vcrTaisyouTsuki_Saishin) THEN
                    翌月棚卸出庫金額 - @mnySyukkoKingaku
                ELSE 翌月棚卸出庫金額
            END
            ,ﾕｰｻﾞID = @vcrUserID
            ,更新日付 = @vcrUpdate
        WHERE
            企業CD = @intKigyouCd
            AND 店舗CD = @intTenpoCd
            AND 部門CD = @intBumonCd
            AND 企業食材CD = @vcrSyokuzaiCd
    END

    /* エラー時はロールバック */
    IF @@error <> 0 GOTO Error_RollBack

    /* レコードデータの読込 */
    FETCH NEXT FROM csrSyukkoNyuuryoku INTO
        @vcrSyokuzaiCd,@mnySyukkoSuu
        ,@mnySyukkoKingaku,@mnySyukkoTanka,@mnyHonbuTanka

END

/* カーソルを閉じる */
Close csrSyukkoNyuuryoku

/* カーソルを削除 */
DEALLOCATE csrSyukkoNyuuryoku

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

