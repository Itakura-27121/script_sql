if exists (select * from dbo.sysobjects where id = object_id(N'[PG_棚卸入力更新]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PG_棚卸入力更新
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE PG_棚卸入力更新
     @intKigyouCd int              --企業CD
    ,@vcrTanaoroshibi varchar(10)  --棚卸日
    ,@intTenpoCd int               --店舗CD
    ,@intBumonCd int               --部門CD
    ,@vcrSessionID varchar(20)     --ｾｯｼｮﾝID
    ,@vcrSysDate varchar(19)       --作成日時
    ,@vcrUserID varchar(8)         --ﾕｰｻﾞID
    ,@vcrUpdate varchar(19)        --更新日付

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: PG_棚卸入力更新
//  版数　　: 001
//  機能概要: 棚卸F、在庫Fの更新
//  引数　　: @intKigyouCd int             企業CD
//  　　　　: @vcrTanaoroshibi varchar(10) 棚卸日
//  　　　　: @intTenpoCd int              店舗CD
//  　　　　: @intBumonCd int              部門CD
//  　　　　: @vcrSessionID varchar(20)    ｾｯｼｮﾝID
//  　　　　: @vcrSysDate varchar(19)      作成日時
//  戻り値　:
//  備考　　:
//  更新履歴: 2002/04/15    Rev 1.0.0 by 田代
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       */
/*------------------*/

--カーソル定義
DECLARE csrTanaoroshiNyuuryoku CURSOR FOR
    SELECT
         企業食材CD
        ,棚卸数
        ,棚卸金額
        ,棚卸単価
        ,本部最終仕入単価
    FROM
        WG_棚卸入力
    WHERE
        SESSIONID = @vcrSessionID
        AND 作成日時 = @vcrSysDate
        AND 処理区分 = 1

DECLARE @vcrNengetsu varchar(7)                 --年月
DECLARE @vcrSyokuzaiCd varchar(13)              --企業食材CD
DECLARE @mnyTanaoroshiSuu money                 --棚卸数
DECLARE @mnyTanaoroshiSuu2 money                --棚卸数
DECLARE @mnyTanaoroshiKingaku money             --棚卸金額
DECLARE @mnyTanaoroshiTanka money               --棚卸単価
DECLARE @mnyHonbuTanka money                    --本部最終仕入単価
DECLARE @intKessanbi int                        --決算日
DECLARE @intGetsudoFlg int                      --月度ﾌﾗｸﾞ

DECLARE @vcrDefalutNengetsu varchar(7)          --既定年月
DECLARE @vcrSaishinTanaoroshibi  varchar(10)    --最新棚卸日
DECLARE @vcrTaisyouTsuki_Saishin varchar(10)    --処理対象月最新棚卸日
DECLARE @vcrTanaoroshiNengetsu varchar(7)       --棚卸年月
DECLARE @intTsukiKbn int                        --月区分 (0:当月,1:翌月)
DECLARE @intSaishinTsukiKbn int                 --最新棚卸日月区分 (0:当月,1:翌月)
DECLARE @vcrGetsudoHanni_From varchar(10)       --月度範囲(From)
DECLARE @vcrGetsudoHanni_To varchar(10)         --月度範囲(TO)
DECLARE @vcrTougetsuKaishibi varchar(10)        --当月開始日
DECLARE @vcrYokugetsudo varchar(7)              --翌月度
DECLARE @vcrYokugetsuShimebi varchar(10)        --翌月締年月日
DECLARE @vcrTanaoroshiYokujitsu varchar(10)     --棚卸翌日
DECLARE @mnyTanaoroshigoHendouSuu money         --変動数量
DECLARE @mnyTanaoroshigoHendouKingaku money     --変動金額

DECLARE @mnyTanaoroshiSyukkoSuu_T money         --当月棚卸出庫数
DECLARE @mnyTanaoroshiSyukkoKin_T money         --当月棚卸出庫金額
DECLARE @mnyTanaoroshiSyukkoSuu_Y money         --当月棚卸出庫数
DECLARE @mnyTanaoroshiSyukkoKin_Y money         --当月棚卸出庫金額

DECLARE @vcrZaikoF_Koushinbi varchar(10)        --在庫F更新日
DECLARE @intZaikoF_KoushinTsukiKbn int          --在庫F月区分

DECLARE @intWork int                            --ワーク
DECLARE @vcrWork varchar(10)                    --ワーク
                                                
/*------------------*/
/*       処理       */
/*------------------*/

BEGIN TRANSACTION   --トランザクション


--カーソルを開く
OPEN csrTanaoroshiNyuuryoku

--レコードデータの読込
SET @mnyTanaoroshiSuu = NULL
FETCH NEXT FROM csrTanaoroshiNyuuryoku INTO
    @vcrSyokuzaiCd,@mnyTanaoroshiSuu,@mnyTanaoroshiKingaku,@mnyTanaoroshiTanka,@mnyHonbuTanka

--M_企業より決算日を取得
SET @intKessanbi = 1
SELECT
     @intKessanbi = 決算日
    ,@intGetsudoFlg = 月度ﾌﾗｸﾞ
FROM
    M_企業
WHERE
    企業CD = @intKigyouCd

--在庫締年月を取得
SELECT
    @vcrDefalutNengetsu = 締年月
FROM
    M_在庫ｺﾝﾄﾛｰﾙ
WHERE
    企業CD = @intKigyouCd

IF @vcrDefalutNengetsu IS NULL OR @vcrDefalutNengetsu = ''
    --在庫締年月が存在しない場合はシステム日付-1ヶ月度を使用する
    SET @vcrDefalutNengetsu = dbo.fn_GetGetsudo(REPLACE(CONVERT(varchar(10),DateAdd(m,-1,GETDATE())
        ,120),'-','/'),@intKessanbi,@intGetsudoFlg)
ELSE
    --在庫締年月が存在する場合は在庫締年月+1ヶ月を使用する
    SET @vcrDefalutNengetsu = REPLACE(CONVERT(varchar(7),DateAdd(m,1,CONVERT(datetime,@vcrDefalutNengetsu + '/01')),120),'-','/')

--棚卸年月の設定
SET @vcrTanaoroshiNengetsu = dbo.fn_GetGetsudo(@vcrTanaoroshibi,@intKessanbi,@intGetsudoFlg)

--件数分繰り返す
WHILE @@FETCH_STATUS <> -1
BEGIN

    --棚卸ファイル存在チェック
    SELECT
        @intWork = COUNT(*)
    FROM
        G_棚卸F
    WHERE
        企業CD = @intKigyouCd
        AND 店舗CD = @intTenpoCd
        AND 部門CD = @intBumonCd
        AND 年月日 = @vcrTanaoroshibi
        AND 企業食材CD = @vcrSyokuzaiCd

    --棚卸ファイル更新
    IF @intWork = 0
    BEGIN   --存在しない
        --登録
        IF @mnyTanaoroshiSuu IS NOT NULL
            INSERT INTO G_棚卸F(
                 企業CD
                ,店舗CD
                ,部門CD
                ,年月日
                ,企業食材CD
                ,棚卸数
                ,棚卸金額
                ,棚卸単価
                ,ﾕｰｻﾞID
                ,更新日付
            )VALUES(
                 @intKigyouCd
                ,@intTenpoCd
                ,@intBumonCd
                ,@vcrTanaoroshibi
                ,@vcrSyokuzaiCd
                ,@mnyTanaoroshiSuu
                ,@mnyTanaoroshiKingaku
                ,@mnyTanaoroshiTanka
                ,@vcrUserID
                ,@vcrUpdate
            )
    END
    ELSE
    BEGIN   --存在する
        --更新
        IF @mnyTanaoroshiSuu IS NOT NULL
        BEGIN
            UPDATE G_棚卸F
            SET
                 棚卸数 = @mnyTanaoroshiSuu
                ,棚卸金額 = @mnyTanaoroshiKingaku
                ,棚卸単価 = @mnyTanaoroshiTanka
                ,ﾕｰｻﾞID = @vcrUserID
                ,更新日付 = @vcrUpdate
            WHERE
                企業CD = @intKigyouCd
                AND 店舗CD = @intTenpoCd
                AND 部門CD = @intBumonCd
                AND 年月日 = @vcrTanaoroshibi
                AND 企業食材CD = @vcrSyokuzaiCd
        END
        ELSE
        BEGIN 
            DELETE FROM G_棚卸F
            WHERE
                企業CD = @intKigyouCd
                AND 店舗CD = @intTenpoCd
                AND 部門CD = @intBumonCd
                AND 年月日 = @vcrTanaoroshibi
                AND 企業食材CD = @vcrSyokuzaiCd
        END
    END

    --最新棚卸日の取得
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

    --処理対象月最新棚卸日の取得
    SELECT
         @vcrGetsudoHanni_From = 開始日
        ,@vcrGetsudoHanni_To = 終了日
    FROM
        dbo.fn_GetGetsudoHanni(@vcrTanaoroshiNengetsu,@intKessanbi,@intGetsudoFlg)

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

    IF @vcrTaisyouTsuki_Saishin IS NULL
        SET @vcrTaisyouTsuki_Saishin = '1900/01/01'

    --在庫ファイル存在チェック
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
 
    --在庫Fにデータがない場合、在庫ｺﾝﾄﾛｰﾙより求めた年月を使用
    IF @vcrNengetsu IS NULL
        SET @vcrNengetsu = @vcrDefalutNengetsu

    --月区分の設定
    IF @vcrTanaoroshiNengetsu <= @vcrNengetsu
        SET @intTsukiKbn = 0   --当月
    ELSE
        SET @intTsukiKbn = 1   --翌月

    --最新棚卸月区分の設定
    IF dbo.fn_GetGetsudo(@vcrSaishinTanaoroshibi,@intKessanbi,@intGetsudoFlg) <= @vcrNengetsu
        SET @intSaishinTsukiKbn = 0    --当月
    ELSE
        SET @intSaishinTsukiKbn = 1    --翌月

    --在庫ファイル更新
    IF @intWork IS NULL
    BEGIN   --存在しない
        --登録
        IF @mnyTanaoroshiSuu IS NOT NULL
            INSERT INTO G_在庫F(
                 企業CD
                ,店舗CD
                ,部門CD
                ,企業食材CD
                ,年月
                ,現在庫数
                ,現在庫金額
                ,現移動平均単価
                ,当月棚卸出庫数
                ,当月棚卸出庫金額
                ,当月末棚卸数
                ,当月末棚卸金額
                ,当月末最終仕入単価
                ,当月末本部最終仕入単価
                ,翌月棚卸出庫数
                ,翌月棚卸出庫金額
                ,翌月末棚卸数
                ,翌月末棚卸金額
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
                ,@mnyTanaoroshiSuu
                ,@mnyTanaoroshiKingaku
                ,@mnyTanaoroshiTanka
                ,CASE
                    WHEN @intTsukiKbn = 0 THEN - @mnyTanaoroshiSuu
                    ELSE 0
                END
                ,CASE
                    WHEN @intTsukiKbn = 0 THEN -@mnyTanaoroshiKingaku
                    ELSE 0
                END
                ,CASE
                    WHEN @intTsukiKbn = 0 THEN @mnyTanaoroshiSuu
                    ELSE 0
                END
                ,CASE
                    WHEN @intTsukiKbn = 0 THEN @mnyTanaoroshiKingaku
                    ELSE 0
                END
                ,@mnyTanaoroshiTanka
                ,@mnyHonbuTanka
                ,CASE
                    WHEN @intTsukiKbn = 1 THEN -@mnyTanaoroshiSuu
                    ELSE 0
                END
                ,CASE
                    WHEN @intTsukiKbn = 1 THEN -@mnyTanaoroshiKingaku
                    ELSE 0
                END
                ,CASE
                    WHEN @intTsukiKbn = 1 THEN @mnyTanaoroshiSuu
                    ELSE 0
                END
                ,CASE
                    WHEN @intTsukiKbn = 1 THEN @mnyTanaoroshiKingaku
                    ELSE 0
                END
                ,@mnyTanaoroshiTanka
                ,@mnyHonbuTanka
                ,@vcrUserID
                ,@vcrUpdate
            )
    END
    ELSE
    BEGIN   --存在する

        --当月開始日を取得
        SELECT 
            @vcrTougetsuKaishibi = 開始日
        FROM
            dbo.fn_GetGetsudoHanni(@vcrNengetsu,@intKessanbi,@intGetsudoFlg)

        --翌月締日を取得
        SET @vcrYokugetsudo = REPLACE(CONVERT(varchar(7),DATEADD(m,1,CONVERT(datetime
            ,@vcrNengetsu + '/01')),120),'-','/')
        SELECT
            @vcrYokugetsuShimebi = 終了日
        FROM
            dbo.fn_GetGetsudoHanni(@vcrYokugetsudo,@intKessanbi,@intGetsudoFlg)

        --処理対象月の最新棚卸日の場合は更新
        IF @vcrTanaoroshibi >= @vcrTaisyouTsuki_Saishin
        BEGIN
            --未入力の場合は前回棚卸
            IF @mnyTanaoroshiSuu IS NULL
            BEGIN
                SET @vcrZaikoF_Koushinbi = NULL
                SET @mnyTanaoroshiSuu = 0
                SET @mnyTanaoroshiKingaku = 0
                SELECT
                     @vcrZaikoF_Koushinbi = 年月日
                    ,@mnyTanaoroshiSuu = 棚卸数
                    ,@mnyTanaoroshiKingaku = 棚卸金額
                FROM
                    G_棚卸F
                WHERE
                    企業CD = @intKigyouCd
                    AND 店舗CD = @intTenpoCd
                    AND 部門CD = @intBumonCd
                    AND 年月日 = (
                    SELECT
                        MAX(年月日)
                    FROM
                        G_棚卸F
                    WHERE
                        企業CD = @intKigyouCd
                        AND 店舗CD = @intTenpoCd
                        AND 部門CD = @intBumonCd
                        AND 年月日 >= @vcrTougetsuKaishibi
                        AND 年月日 < @vcrTanaoroshibi
                        AND 企業食材CD = @vcrSyokuzaiCd
                    )
                    AND 企業食材CD = @vcrSyokuzaiCd
            END
            ELSE
                SET @vcrZaikoF_Koushinbi = @vcrTanaoroshibi

            --在庫F更新棚卸日月区分の設定
            IF dbo.fn_GetGetsudo(@vcrZaikoF_Koushinbi,@intKessanbi,@intGetsudoFlg) <= @vcrNengetsu
                SET @intZaikoF_KoushinTsukiKbn = 0    --当月
            ELSE
                SET @intZaikoF_KoushinTsukiKbn = 1    --翌月

            --棚卸翌日を取得
            IF @vcrZaikoF_Koushinbi IS NULL
                SET @vcrTanaoroshiYokujitsu = @vcrTougetsuKaishibi
            ELSE
                SET @vcrTanaoroshiYokujitsu = REPLACE(CONVERT(varchar(10),DATEADD(d,1
                    ,CONVERT(datetime,@vcrZaikoF_Koushinbi)),120),'-','/')                              

            --棚卸後の変動数を計算
            SELECT
                 @mnyTanaoroshigoHendouSuu = 変動数量
                ,@mnyTanaoroshigoHendouKingaku = 変動金額
            FROM
                dbo.fn_GetZaikoHendou(@intKigyouCd,@intTenpoCd,@intBumonCd,@vcrTanaoroshiYokujitsu
                    ,@vcrYokugetsuShimebi,@vcrSyokuzaiCd)

            --棚卸出庫数、金額の算出
            SELECT
                 @mnyTanaoroshiSyukkoSuu_T = CASE
                    WHEN @intTsukiKbn = 0 THEN
                        CASE
                            WHEN @vcrZaikoF_Koushinbi IS NULL 
                                OR @intTsukiKbn <> @intZaikoF_KoushinTsukiKbn THEN 0
                            ELSE G_在庫F.前月末棚卸数 + 在庫変動Tbl.変動数量 - @mnyTanaoroshiSuu
                        END
                    ELSE G_在庫F.当月棚卸出庫数
                END
                ,@mnyTanaoroshiSyukkoKin_T = CASE
                    WHEN @intTsukiKbn = 0 THEN
                        CASE
                            WHEN @vcrZaikoF_Koushinbi IS NULL 
                                OR @intTsukiKbn <> @intZaikoF_KoushinTsukiKbn THEN 0
                            ELSE G_在庫F.前月末棚卸金額 + 在庫変動Tbl.変動金額 - @mnyTanaoroshiKingaku
                        END
                    ELSE G_在庫F.当月棚卸出庫金額
                END
                ,@mnyTanaoroshiSyukkoSuu_Y = CASE
                    WHEN @intTsukiKbn = 0 THEN
                        CASE
                            WHEN @vcrZaikoF_Koushinbi IS NULL 
                                OR @intTsukiKbn <> @intZaikoF_KoushinTsukiKbn THEN 
                                G_在庫F.前月末棚卸数 + 在庫変動Tbl.変動数量 - G_在庫F.翌月末棚卸数 
                            ELSE G_在庫F.翌月棚卸出庫数 - (G_在庫F.前月末棚卸数 + 在庫変動Tbl.変動数量  
                                - @mnyTanaoroshiSuu - G_在庫F.当月棚卸出庫数) 
                        END
                    ELSE
                        CASE
                            WHEN @vcrZaikoF_Koushinbi IS NULL THEN 0
                            ELSE G_在庫F.前月末棚卸数 + 在庫変動Tbl.変動数量 - G_在庫F.当月棚卸出庫数 
                                - @mnyTanaoroshiSuu
                        END
                 END                    
                ,@mnyTanaoroshiSyukkoKin_Y = CASE
                    WHEN @intTsukiKbn = 0 THEN
                        CASE
                            WHEN @vcrZaikoF_Koushinbi IS NULL 
                                OR @intTsukiKbn <> @intZaikoF_KoushinTsukiKbn THEN 
                                G_在庫F.前月末棚卸金額 + 在庫変動Tbl.変動金額 - G_在庫F.翌月末棚卸金額 
                            ELSE G_在庫F.翌月棚卸出庫金額 - (G_在庫F.前月末棚卸金額 + 在庫変動Tbl.変動金額 
                                - @mnyTanaoroshiKingaku - G_在庫F.当月棚卸出庫金額) 
                        END
                    ELSE
                        CASE
                            WHEN @vcrZaikoF_Koushinbi IS NULL THEN 0
                            ELSE G_在庫F.前月末棚卸金額 + 在庫変動Tbl.変動金額 - G_在庫F.当月棚卸出庫金額 
                                - @mnyTanaoroshiKingaku
                        END
                 END                    
            FROM
                G_在庫F
                LEFT JOIN dbo.fn_GetZaikoHendou(@intKigyouCd,@intTenpoCd,@intBumonCd
                    ,@vcrTougetsuKaishibi,@vcrZaikoF_Koushinbi,@vcrSyokuzaiCd)
                AS 在庫変動Tbl ON G_在庫F.企業食材CD = 在庫変動Tbl.企業食材CD
            WHERE
                G_在庫F.企業CD = @intKigyouCd
                AND G_在庫F.店舗CD = @intTenpoCd
                AND G_在庫F.部門CD = @intBumonCd
                AND G_在庫F.企業食材CD = @vcrSyokuzaiCd

            UPDATE G_在庫F
            SET
                 現在庫数 =
                CASE
                    WHEN @vcrTanaoroshibi >= @vcrSaishinTanaoroshibi THEN
                        CASE 
                            WHEN @vcrZaikoF_Koushinbi IS NULL THEN 
                                前月末棚卸数 + @mnyTanaoroshigoHendouSuu
                            ELSE @mnyTanaoroshiSuu + @mnyTanaoroshigoHendouSuu
                        END
                    ELSE 現在庫数
                END
                ,現在庫金額 =
                CASE
                    WHEN @vcrTanaoroshibi >= @vcrSaishinTanaoroshibi THEN
                        CASE 
                            WHEN @vcrZaikoF_Koushinbi IS NULL THEN
                                前月末棚卸数 - @mnyTanaoroshigoHendouKingaku
                            ELSE @mnyTanaoroshiKingaku + @mnyTanaoroshigoHendouKingaku
                        END
                    ELSE 現在庫金額
                END
                ,当月棚卸出庫数 = @mnyTanaoroshiSyukkoSuu_T
                ,当月棚卸出庫金額 = @mnyTanaoroshiSyukkoKin_T
                ,当月末棚卸数 =
                CASE
                    WHEN @intTsukiKbn = 0 THEN @mnyTanaoroshiSuu
                    ELSE 当月末棚卸数
                END
                ,当月末棚卸金額 =
                CASE
                    WHEN @intTsukiKbn = 0 THEN @mnyTanaoroshiKingaku
                    ELSE 当月末棚卸金額
                END
                ,翌月棚卸出庫数 =
                CASE
                    WHEN @intSaishinTsukiKbn = 1 OR @intTsukiKbn = 1 THEN @mnyTanaoroshiSyukkoSuu_Y
                    ELSE 翌月棚卸出庫数
                END
                ,翌月棚卸出庫金額 =
                CASE
                    WHEN @intSaishinTsukiKbn = 1 OR @intTsukiKbn = 1 THEN @mnyTanaoroshiSyukkoKin_Y
                    ELSE 翌月棚卸出庫金額
                END
               ,翌月末棚卸数 =
                CASE
                    WHEN @intTsukiKbn = 1 THEN
                        CASE
                            WHEN @intZaikoF_KoushinTsukiKbn = 0 THEN 0
                            ELSE @mnyTanaoroshiSuu
                        END 
                    ELSE 翌月末棚卸数
                END
                ,翌月末棚卸金額 =
                CASE
                    WHEN @intTsukiKbn = 1 THEN
                        CASE
                            WHEN @intZaikoF_KoushinTsukiKbn = 0 THEN 0
                            ELSE @mnyTanaoroshiKingaku
                        END 
                    ELSE 翌月末棚卸金額
                END
                ,ﾕｰｻﾞID = @vcrUserID
                ,更新日付 = @vcrUpdate
            WHERE
                企業CD = @intKigyouCd
                AND 店舗CD = @intTenpoCd
                AND 部門CD = @intBumonCd
                AND 企業食材CD = @vcrSyokuzaiCd
        END
    END

    --エラー時はロールバック
    IF @@error <> 0 GOTO Error_RollBack

    --次レコードデータの読込
    SET @mnyTanaoroshiSuu = NULL
    FETCH NEXT FROM csrTanaoroshiNyuuryoku INTO
        @vcrSyokuzaiCd,@mnyTanaoroshiSuu,@mnyTanaoroshiKingaku,@mnyTanaoroshiTanka,@mnyHonbuTanka

END

--カーソルを閉じる
Close csrTanaoroshiNyuuryoku

--カーソルを削除
DEALLOCATE csrTanaoroshiNyuuryoku

COMMIT TRANSACTION          --コミット
RETURN 0

--エラー時処理
Error_RollBack:
    ROLLBACK TRANSACTION    --ロールバック
    RETURN -1

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

