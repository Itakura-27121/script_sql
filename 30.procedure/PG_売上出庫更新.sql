if exists (select * from dbo.sysobjects where id = object_id(N'[PG_売上出庫更新]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PG_売上出庫更新
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE PG_売上出庫更新

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: PG_売上出庫更新
//  版数　　: 001
//  機能概要: 出庫F、在庫Fの更新
//  引数　　:
//  戻り値　:
//  備考　　:
//  更新履歴: 2002/03/26     Rev 1.0.0 by 田代
//  更新履歴: 2007/06/18     Rev 7.6.18 by 山村 処理対象を前日までに変更(暫定対策)
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  流れ　　:
//
//  全企業全店舗分繰り返す
//　｜　M_在庫ｺﾝﾄﾛｰﾙとG_売上出庫管理Fより処理対象日付範囲を設定
//　｜　処理対象日付範囲分繰り返す
//　｜　｜　　トランザクション開始
//　｜　｜　　A_日別ﾒﾆｭｰFよりレシピ展開しワークへ
//　｜　｜　　ワークよりG_出庫F、G_在庫Fを更新
//　｜　｜　　G_売上出庫管理Fを更新
//　｜　｜　　コミット
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       */
/*------------------*/

DECLARE @intKigyouCd int                        /* 企業CD */
DECLARE @vcrKigyouNm varchar(50)                /* 企業名称 */
DECLARE @intGyoutaiCd int                       /* 業態CD */
DECLARE @intTenpoCd int                         /* 店舗CD */
DECLARE @vcrTenpoNm varchar(50)                 /* 店舗名称 */
DECLARE @intMenuCd int                          /* ﾒﾆｭｰCD */
DECLARE @intMenuSuu int                         /* ﾒﾆｭｰ売上数 */
DECLARE @intKessanbi int                        /* 決算日 */
DECLARE @intGetsudoFlg int                      /* 月度フラグ */
DECLARE @vcrShime varchar(7)                    /* 締年月 */
DECLARE @vcrSaisyuuSyoribi varchar(10)          /* 最終出庫処理日(G_売上出庫管理F.売上日) */
DECLARE @vcrSyokuzaiCd varchar(13)              /* 企業食材CD */
DECLARE @mnySyokuzaiSuu money                   /* 数量 */
DECLARE @mnySyokuzaiKingaku money               /* 金額 */
DECLARE @mnyTanka money                         /* 単価 */
DECLARE @mnyTanka_Hnb money                     /* 本部最終仕入単価 */
DECLARE @mnyTyouriBairitsu money                /* 調理倍率 */
DECLARE @vcrTanaoroshibi varchar(10)            /* 棚卸日 */
DECLARE @intTenpoSuu int                        /* 店舗数 */

DECLARE @vcrNengetsu varchar(7)                 /* 年月 */
DECLARE @vcrDefalutNengetsu varchar(7)          /* 既定年月 */
DECLARE @vcrSaishinTanaoroshibi  varchar(10)    /* 最新棚卸日 */
DECLARE @vcrTaisyouTsuki_Saishin varchar(10)    /* 処理対象月最新棚卸日 */
DECLARE @intTsukiKbn int                        /* 月区分 (0:当月,1:翌月) */
DECLARE @vcrTaisyouGetsudo varchar(7)           /* 処理対象月度 */

DECLARE @vcrSyoribi varchar(10)                 /* 処理対象日 */
DECLARE @vcrSyoribi_To varchar(10)              /* 処理対象日(T0) */
DECLARE @vcrTaisyouGetsudoHanni_From varchar(10)        /* 処理対象月度開始日 */
DECLARE @vcrTaisyouGetsudoHanni_To varchar(10)          /* 処理対象月度終了日 */
                                                                
DECLARE @vcrSysDate varchar(10)                 /* システム日付(yyyy/mm/dd) */
DECLARE @vcrSysDate_Long varchar(19)            /* システム日付(yyyy/mm/dd hh:nn:ss) */
DECLARE @vcrProgId varchar(8)                   /* プログラムID */
SET @vcrProgId = 'GGP110'
DECLARE @vcrMailAddress varchar(50)             /* メールアドレス */
DECLARE @vcrStartTime varchar(19)               /* 開始時間 */
DECLARE @vcrEndTime varchar(19)                 /* 終了時間 */
DECLARE @intMailF_RowCnt int                    /* エラー件数 */
DECLARE @vcrMessage varchar(300)                /* メッセージ */
DECLARE @intTenpoCount int                      /* 更新対象店舗数 */
DECLARE @intErrorTenpoCount int                 /* エラー発生店舗数 */

DECLARE @intWork int                            /* ワーク */
DECLARE @intRetValue int                        /* 戻り値 */

/*------------------*/
/*       処理       */
/*------------------*/

/* 一時ファイル作成 */
CREATE TABLE #食材出庫(
     ﾒﾆｭｰCD numeric(8,0)
    ,企業食材CD varchar(13)
    ,数量 money
    ,廃棄率込み数量 money
)
CREATE TABLE #ﾒｰﾙF(
     行番号 numeric(5,0)
    ,ﾒｯｾｰｼﾞ varchar(200)
)

/* システム日付の設定 */
SET @vcrSysDate_Long = REPLACE(CONVERT(varchar(19),GETDATE(),120),'-','/')
SET @vcrSysDate = LEFT(@vcrSysDate_Long,10)

/* バッチ開始時間の設定 */
SET @vcrStartTime = REPLACE(CONVERT(varchar(19),GETDATE(),120),'-','/')

/* エラー件数初期化 */
SET @intMailF_RowCnt = 2
SET @intTenpoCount = 0
SET @intErrorTenpoCount = 0

/* メールアドレスの取得 */
SELECT
    @vcrMailAddress = ASP担当ﾒｰﾙｱﾄﾞﾚｽ
FROM
    M_ｺﾝﾄﾛｰﾙ
WHERE
    ID=1

/* カーソル定義--企業マスタ-- */
DECLARE csrKigyouM CURSOR FOR
    SELECT
         M_企業.企業CD
        ,M_企業.企業名称
        ,COUNT(M_店舗.企業CD)
    FROM
        M_店舗 INNER JOIN M_企業
        ON (M_店舗.企業CD = M_企業.企業CD)
    GROUP BY
        M_企業.企業CD,M_企業.企業名称

/* カーソルを開く--企業マスタ--  */
OPEN csrKigyouM

/* レコードデータの読込--企業マスタ-- */
FETCH NEXT FROM csrKigyouM INTO
    @intKigyouCd,@vcrKigyouNm,@intTenpoSuu

/* 件数分繰り返す */
WHILE @@FETCH_STATUS <> -1
BEGIN

    /* M_企業より決算日を取得 */
    SET @intKessanbi = 1
    SELECT
         @intKessanbi = 決算日
        ,@intGetsudoFlg = 月度ﾌﾗｸﾞ
    FROM
        M_企業
    WHERE
        企業CD = @intKigyouCd

    /* 在庫管理ｺﾝﾄﾛｰﾙより年月を取得 */
    SET @intWork = NULL
    SET @vcrShime = NULL
    SELECT
         @intWork = 企業CD
        ,@vcrShime = 締年月
    FROM
        M_在庫ｺﾝﾄﾛｰﾙ
    WHERE
        企業CD = @intKigyouCd

/* 在庫管理ｺﾝﾄﾛｰﾙにデータが存在しない場合は在庫管理をしない 2002/04/18 by nakamoto ---s */

    IF @intWork IS NULL GOTO NextKigyou

/* 在庫管理ｺﾝﾄﾛｰﾙにデータが存在しない場合は在庫管理をしない 2002/04/18 by nakamoto ---e */


    /* カーソル定義--店舗マスタ-- */
    DECLARE csrTenpoM CURSOR FOR
        SELECT
             業態CD
            ,店舗CD
            ,店舗名称
        FROM
            M_店舗
        WHERE
            企業CD = @intKigyouCd
    
    /* カーソルを開く--店舗マスタ--  */
    OPEN csrTenpoM
    
    /* レコードデータの読込--店舗マスタ-- */
    FETCH NEXT FROM csrTenpoM INTO
        @intGyoutaiCd,@intTenpoCd,@vcrTenpoNm
                                    
    /* 件数分繰り返す */
    WHILE @@FETCH_STATUS <> -1
    BEGIN
    
        /* 売上出庫管理Fより売上日を取得 */
        SET @vcrSaisyuuSyoribi = NULL
        SELECT
            @vcrSaisyuuSyoribi = 売上日
        FROM
            G_売上出庫管理F
        WHERE
            企業CD = @intKigyouCd
            AND 店舗CD = @intTenpoCD
    
        IF @vcrShime IS NULL OR @vcrShime = ''
        BEGIN
            /* 締年月が存在しない場合はシステム日付-2ヶ月&決算日を設定 */
            /* 処理範囲(From) = システム日付-2ヶ月の決算日 */
            SET @vcrSyoribi = dbo.fn_GetShimebi(REPLACE(CONVERT(varchar(10),DATEADD(m,-2,GETDATE())
                 ,120),'-','/'),@intKessanbi)
            /* 処理範囲(To)の設定 = システム日付の決算日*/
            SET @vcrSyoribi_To = dbo.fn_GetShimebi(@vcrSysDate,@intKessanbi)
        END
        ELSE
        BEGIN
            /* 締年月が存在する場合 */
            /* 処理範囲(From) = 締年月の決算日*/
            SET @vcrSyoribi = dbo.fn_GetGetsudoShimebi(@vcrShime,@intKessanbi,@intGetsudoFlg)
            /* 処理範囲(To) = 締年月+2ヶ月の決算日*/
            SET @vcrSyoribi_To = dbo.fn_GetGetsudoShimebi(REPLACE(CONVERT(varchar(7),DATEADD(m,2,
                CONVERT(datetime,@vcrShime + '/01')),120),'-','/'),@intKessanbi,@intGetsudoFlg)
        END
    
        /* Fromより売上出庫管理Fの売上日が未来であれば置き換え */
        IF @vcrSyoribi < @vcrSaisyuuSyoribi AND @vcrSaisyuuSyoribi IS NOT NULL
            SET @vcrSyoribi = @vcrSaisyuuSyoribi
    
        /* システム日付よりToが未来であったら置き換え */
        IF @vcrSyoribi_To > @vcrSysDate
            SET @vcrSyoribi_To = @vcrSysDate
    
        /* 在庫Fの締日を設定 */
        IF @vcrShime IS NULL OR @vcrShime = ''
            /* 在庫締年月が存在しない場合はシステム日付-1ヶ月度を使用する */
            SET @vcrDefalutNengetsu = dbo.fn_GetGetsudo(REPLACE(CONVERT(varchar(10),DateAdd(m,-1,GETDATE())
                ,120),'-','/'),@intKessanbi,@intGetsudoFlg)
        ELSE
            /* 在庫締年月が存在する場合は在庫締年月+1ヶ月度を使用する */
            SET @vcrDefalutNengetsu = REPLACE(CONVERT(varchar(7),DateAdd(m,1,CONVERT(datetime,@vcrShime + '/01')),120),'-','/')
    
        /* 翌日より処理 */
        SET @vcrSyoribi = REPLACE(CONVERT(varchar,DATEADD(d,1,CONVERT(datetime,@vcrSyoribi)),120),'-','/')
    
        /* 日数分繰り返す */
--        WHILE @vcrSyoribi <= @vcrSyoribi_To
        WHILE @vcrSyoribi < @vcrSyoribi_To
        BEGIN
            BEGIN TRANSACTION   /* トランザクション */
                                
            /* 出庫日より対象月度を取得 */
            SET @vcrTaisyouGetsudo = dbo.fn_GetGetsudo(@vcrSyoribi,@intKessanbi,@intGetsudoFlg)
            
            /* カーソル定義--日別メニュー売上-- */
            DECLARE csrHibetsuMenu CURSOR FOR
                SELECT
                     ﾒﾆｭｰCD
                    ,数量
                FROM
                    A_日別ﾒﾆｭｰF
                WHERE
                    企業CD = @intKigyouCd
                    AND 店舗CD = @intTenpoCD
                    AND 売上日 = @vcrSyoribi
    
            /* カーソルを開く--日別メニュー売上-- */
            OPEN csrHibetsuMenu
    
            /* レコードデータの読込--日別メニュー売上-- */
            FETCH NEXT FROM csrHibetsuMenu INTO
                @intMenuCd,@intMenuSuu
    
            /* 件数分繰り返す */
            WHILE @@FETCH_STATUS <> -1
            BEGIN
                /* レシピ展開 */
                INSERT INTO #食材出庫
                EXEC @intRetValue = PG_ﾚｼﾋﾟ展開
                    @intKigyouCd,@intGyoutaiCd,@intMenuCd,0,@intMenuSuu
    
                /* 次レコードデータの読込--日別メニュー売上-- */
                FETCH NEXT FROM csrHibetsuMenu INTO
                    @intMenuCd,@intMenuSuu
            END
    
            /* カーソルを閉じる--日別メニュー売上-- */
            Close csrHibetsuMenu
    
            /* カーソルを削除--日別メニュー売上-- */
            DEALLOCATE csrHibetsuMenu
    
            /* カーソル定義--食材出庫-- */
            DECLARE csrSyokuzaiShukko CURSOR FOR
                SELECT
                     #食材出庫.ﾒﾆｭｰCD
                    ,#食材出庫.企業食材CD
                    ,#食材出庫.廃棄率込み数量
                    ,ISNULL(
                    CASE
                        WHEN G_在庫F.年月 = @vcrTaisyouGetsudo THEN G_在庫F.当月末最終仕入単価
                        ELSE G_在庫F.翌月末最終仕入単価
                    END,
                    CASE
                        WHEN @vcrSyoribi < VM_企業店舗食材.新仕入先開始日 THEN
                            CASE
                                WHEN @vcrSyoribi < VM_企業店舗食材.新単価開始日 THEN
                                    VM_企業店舗食材.店舗旧売価
                                ELSE VM_企業店舗食材.店舗新売価
                            END
                        ELSE
                            CASE
                                WHEN @vcrSyoribi < VM_企業店舗食材.新新単価開始日 THEN
                                    VM_企業店舗食材.新店舗旧売価
                                ELSE VM_企業店舗食材.新店舗新売価
                            END
                    END) AS 単価
                FROM
                    (#食材出庫 INNER JOIN VM_企業店舗食材
                    ON #食材出庫.企業食材CD = VM_企業店舗食材.企業食材CD)
                    LEFT JOIN G_在庫F
                    ON (VM_企業店舗食材.企業CD = G_在庫F.企業CD
                    AND VM_企業店舗食材.店舗CD = G_在庫F.店舗CD
                    AND VM_企業店舗食材.企業食材CD = G_在庫F.企業食材CD
                    AND G_在庫F.部門CD = 0)
                WHERE
                    VM_企業店舗食材.企業CD = @intKigyouCd
                    AND VM_企業店舗食材.店舗CD = @intTenpoCd
    
            /* カーソルを開く--食材出庫-- */
            OPEN csrSyokuzaiShukko
    
            /* レコードデータの読込--食材出庫-- */
            FETCH NEXT FROM csrSyokuzaiShukko INTO
                @intMenuCd,@vcrSyokuzaiCd,@mnySyokuzaiSuu,@mnyTanka
    
            /* 件数分繰り返す */
            WHILE @@FETCH_STATUS <> -1
            BEGIN
                /* 出庫F存在チェック */
                SET @intWork = NULL
                SELECT
                    @intWork = 企業CD
                FROM
                    G_出庫F
                WHERE
                    企業CD = @intKigyouCd
                    AND 店舗CD = @intTenpoCD
                    AND 部門CD = 0
                    AND 出庫日 = @vcrSyoribi
                    AND 出庫区分 = 0
                    AND ﾒﾆｭｰCD = @intMenuCd
                    AND 企業食材CD = @vcrSyokuzaiCd
    
                IF @intWork IS NULL
                BEGIN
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
                        ,0
                        ,@vcrSyoribi
                        ,0
                        ,@intMenuCd
                        ,@vcrSyokuzaiCd
                        ,@mnySyokuzaiSuu
                        ,ROUND(@mnySyokuzaiSuu * @mnyTanka,0)
                        ,@mnyTanka
                        ,@vcrProgId
                        ,@vcrSysDate_Long
                    )
                END
                ELSE
                BEGIN
                    UPDATE
                        G_出庫F
                    SET
                         出庫数量 = @mnySyokuzaiSuu
                        ,出庫金額 = ROUND(@mnySyokuzaiSuu * @mnyTanka,0)
                        ,ﾕｰｻﾞID = @vcrProgId
                        ,更新日付 = @vcrSysDate_Long
                    WHERE
                        企業CD = @intKigyouCd
                        AND 店舗CD = @intTenpoCD
                        AND 部門CD = 0
                        AND 出庫日 = @vcrSyoribi
                        AND 出庫区分 = 0
                        AND ﾒﾆｭｰCD = @intMenuCd
                        AND 企業食材CD = @vcrSyokuzaiCd
                END
    
                /* エラーチェック */
                IF @@Error <> 0
                BEGIN
                    /* ロールバック */
                    ROLLBACK TRANSACTION
    
                    /* ﾒｰﾙF登録 */
                    SET @vcrMessage = '出庫ファイルの更新に失敗しました(企業:' + @vcrKigyouNm
                        + ',店舗:' + @vcrTenpoNm + ',出庫日:' + @vcrSyoribi
                        + ',ﾒﾆｭｰCD:' + CONVERT(varchar(8),@intMenuCd)
                        + ',企業食材CD:' + @vcrSyokuzaiCd + ')'
                    INSERT INTO #ﾒｰﾙF (行番号,ﾒｯｾｰｼﾞ)VALUES(@intMailF_RowCnt,@vcrMessage)
                    SET @intMailF_RowCnt = @intMailF_RowCnt + 1
    
                    /* カーソルを閉じる--食材出庫-- */
                    Close csrSyokuzaiShukko
            
                    /* カーソルを削除--食材出庫-- */
                    DEALLOCATE csrSyokuzaiShukko
    
                    /* 処理店舗数カウントアップ */
                    SET @intErrorTenpoCount = @intErrorTenpoCount + 1
    
                    /* 次のデータへ */
                    GOTO NextTenpo
                END
    
                /* レコードデータの読込--食材出庫-- */
                FETCH NEXT FROM csrSyokuzaiShukko INTO
                    @intMenuCd,@vcrSyokuzaiCd,@mnySyokuzaiSuu,@mnyTanka
    
            END
    
            /* カーソルを閉じる--食材出庫-- */
            Close csrSyokuzaiShukko
    
            /* カーソルを削除--食材出庫-- */
            DEALLOCATE csrSyokuzaiShukko
    
            /* 在庫F更新 */
            /* カーソル定義--食材出庫(Group By 企業食材CD)-- */
            DECLARE csrSyokuzaiShukko CURSOR FOR
                SELECT
                     #食材出庫.企業食材CD
                    ,SUM(#食材出庫.廃棄率込み数量)
                    ,SUM(ROUND(#食材出庫.廃棄率込み数量 * 
                    ISNULL(
                    CASE
                        WHEN G_在庫F.年月 = @vcrTaisyouGetsudo THEN G_在庫F.当月末最終仕入単価
                        ELSE G_在庫F.翌月末最終仕入単価
                    END,
                    CASE
                        WHEN @vcrSyoribi < VM_企業店舗食材.新仕入先開始日 THEN
                            CASE
                                WHEN @vcrSyoribi < VM_企業店舗食材.新単価開始日 THEN
                                    VM_企業店舗食材.店舗旧売価
                                ELSE VM_企業店舗食材.店舗新売価
                            END
                        ELSE
                            CASE
                                WHEN @vcrSyoribi < VM_企業店舗食材.新新単価開始日 THEN
                                    VM_企業店舗食材.新店舗旧売価
                                ELSE VM_企業店舗食材.新店舗新売価
                            END
                    END),0))
                    ,ISNULL(
                    CASE
                        WHEN G_在庫F.年月 = @vcrTaisyouGetsudo THEN G_在庫F.当月末最終仕入単価
                        ELSE G_在庫F.翌月末最終仕入単価
                    END,
                    CASE
                        WHEN @vcrSyoribi < VM_企業店舗食材.新仕入先開始日 THEN
                            CASE
                                WHEN @vcrSyoribi < VM_企業店舗食材.新単価開始日 THEN
                                    VM_企業店舗食材.店舗旧売価
                                ELSE VM_企業店舗食材.店舗新売価
                            END
                        ELSE
                            CASE
                                WHEN @vcrSyoribi < VM_企業店舗食材.新新単価開始日 THEN
                                    VM_企業店舗食材.新店舗旧売価
                                ELSE VM_企業店舗食材.新店舗新売価
                            END
                    END) AS 単価
                    ,ISNULL(
                    CASE
                        WHEN G_在庫F.年月 = @vcrTaisyouGetsudo THEN G_在庫F.当月末本部最終仕入単価
                        ELSE G_在庫F.翌月末本部最終仕入単価
                    END,
                    CASE
                        WHEN @vcrSyoribi < VM_企業店舗食材.新仕入先開始日 THEN
                            CASE
                                WHEN @vcrSyoribi < VM_企業店舗食材.新単価開始日 THEN
                                    VM_企業店舗食材.本部旧売価
                                ELSE VM_企業店舗食材.本部新売価
                            END
                        ELSE
                            CASE
                                WHEN @vcrSyoribi < VM_企業店舗食材.新新単価開始日 THEN
                                    VM_企業店舗食材.新本部旧売価
                                ELSE VM_企業店舗食材.新本部新売価
                            END
                    END) AS 本部単価
                FROM
                    (#食材出庫 INNER JOIN VM_企業店舗食材
                    ON #食材出庫.企業食材CD = VM_企業店舗食材.企業食材CD)
                    LEFT JOIN G_在庫F
                    ON (VM_企業店舗食材.企業CD = G_在庫F.企業CD
                    AND VM_企業店舗食材.店舗CD = G_在庫F.店舗CD
                    AND VM_企業店舗食材.企業食材CD = G_在庫F.企業食材CD
                    AND G_在庫F.部門CD = 0)
                WHERE
                    VM_企業店舗食材.企業CD = @intKigyouCd
                    AND VM_企業店舗食材.店舗CD = @intTenpoCd
                GROUP BY
                    #食材出庫.企業食材CD,ISNULL(
                    CASE
                        WHEN G_在庫F.年月 = @vcrTaisyouGetsudo THEN G_在庫F.当月末最終仕入単価
                        ELSE G_在庫F.翌月末最終仕入単価
                    END,
                    CASE
                        WHEN @vcrSyoribi < VM_企業店舗食材.新仕入先開始日 THEN
                            CASE
                                WHEN @vcrSyoribi < VM_企業店舗食材.新単価開始日 THEN
                                    VM_企業店舗食材.店舗旧売価
                                ELSE VM_企業店舗食材.店舗新売価
                            END
                        ELSE
                            CASE
                                WHEN @vcrSyoribi < VM_企業店舗食材.新新単価開始日 THEN
                                    VM_企業店舗食材.新店舗旧売価
                                ELSE VM_企業店舗食材.新店舗新売価
                            END
                    END)
					,ISNULL(
                    CASE
                        WHEN G_在庫F.年月 = @vcrTaisyouGetsudo THEN G_在庫F.当月末本部最終仕入単価
                        ELSE G_在庫F.翌月末本部最終仕入単価
                    END,
                    CASE
                        WHEN @vcrSyoribi < VM_企業店舗食材.新仕入先開始日 THEN
                            CASE
                                WHEN @vcrSyoribi < VM_企業店舗食材.新単価開始日 THEN
                                    VM_企業店舗食材.本部旧売価
                                ELSE VM_企業店舗食材.本部新売価
                            END
                        ELSE
                            CASE
                                WHEN @vcrSyoribi < VM_企業店舗食材.新新単価開始日 THEN
                                    VM_企業店舗食材.新本部旧売価
                                ELSE VM_企業店舗食材.新本部新売価
                            END
                    END)
    
            /* カーソルを開く--食材出庫(Group By 企業食材CD)-- */
            OPEN csrSyokuzaiShukko
    
            /* レコードデータの読込--食材出庫(Group By 企業食材CD)-- */
            FETCH NEXT FROM csrSyokuzaiShukko INTO
                @vcrSyokuzaiCd,@mnySyokuzaiSuu,@mnySyokuzaiKingaku,@mnyTanka,@mnyTanka_Hnb
    
            /* 件数分繰り返す */
            WHILE @@FETCH_STATUS <> -1
            BEGIN
                /* 在庫F存在チェック */
                SET @intWork = NULL
                SET @vcrNengetsu = NULL
                SELECT
                     @intWork = 企業CD
                    ,@vcrNengetsu = 年月
                FROM
                    G_在庫F
                WHERE
                    企業CD = @intKigyouCd
                    AND 店舗CD = @intTenpoCD
                    AND 部門CD = 0
                    AND 企業食材CD = @vcrSyokuzaiCd
     
                /* 在庫Fにデータがない場合、在庫ｺﾝﾄﾛｰﾙより求めた年月を使用 */
                IF @vcrNengetsu IS NULL
                    SET @vcrNengetsu = @vcrDefalutNengetsu
    
                /* 更新可能年月か */
                IF (@vcrTaisyouGetsudo <> @vcrNengetsu) AND 
                   (@vcrTaisyouGetsudo <> REPLACE(CONVERT(varchar(7),DATEADD(m,1,@vcrNengetsu + '/01'),120),'-','/'))
                BEGIN
                    /* ロールバック */
                    ROLLBACK TRANSACTION
    
                    /* ﾒｰﾙF登録 */
                    SET @vcrMessage = '在庫締処理が行われていません(企業:' + @vcrKigyouNm
                        + ',店舗:' + @vcrTenpoNm + ',出庫日:' + @vcrSyoribi
                        + ',企業食材CD:' + @vcrSyokuzaiCd + ')'
                    INSERT INTO #ﾒｰﾙF (行番号,ﾒｯｾｰｼﾞ)VALUES(@intMailF_RowCnt,@vcrMessage)
                    SET @intMailF_RowCnt = @intMailF_RowCnt + 1
    
                    /* カーソルを閉じる--食材出庫(Group By 企業食材CD)-- */
                    Close csrSyokuzaiShukko
            
                    /* カーソルを削除--食材出庫(Group By 企業食材CD)-- */
                    DEALLOCATE csrSyokuzaiShukko
    
                    /* 処理店舗数カウントアップ */
                    SET @intErrorTenpoCount = @intErrorTenpoCount + 1
    
                    /* 次のデータへ */
                    GOTO NextTenpo
                END
    
                /* 月区分を設定 */
                IF @vcrNengetsu >= @vcrTaisyouGetsudo
                    SET @intTsukiKbn = 0
                ELSE
                    SET @intTsukiKbn = 1
    
                IF @intWork IS NULL
                BEGIN
                    /* 登録 */
                    INSERT INTO G_在庫F(
                         企業CD
                        ,店舗CD
                        ,部門CD
                        ,企業食材CD
                        ,年月
                        ,現在庫数
                        ,現在庫金額
                        ,現移動平均単価
                        ,当月売上出庫数
                        ,当月売上出庫金額
                        ,当月末最終仕入単価
                        ,当月末本部最終仕入単価
                        ,翌月売上出庫数
                        ,翌月売上出庫金額
                        ,翌月末最終仕入単価
                        ,翌月末本部最終仕入単価
                        ,ﾕｰｻﾞID
                        ,更新日付
                    )VALUES(
                         @intKigyouCd
                        ,@intTenpoCd
                        ,0
                        ,@vcrSyokuzaiCd
                        ,@vcrNengetsu
                        ,-@mnySyokuzaiSuu
                        ,-@mnySyokuzaiKingaku
                        ,@mnyTanka
                        ,CASE
                            WHEN @intTsukiKbn = 0 THEN @mnySyokuzaiSuu
                            ELSE 0
                        END
                        ,CASE
                            WHEN @intTsukiKbn = 0 THEN @mnySyokuzaiKingaku
                            ELSE 0
                        END
                        ,@mnyTanka
                        ,@mnyTanka_Hnb
                        ,CASE
                            WHEN @intTsukiKbn = 1 THEN @mnySyokuzaiSuu
                            ELSE 0
                        END
                        ,CASE
                            WHEN @intTsukiKbn = 1 THEN @mnySyokuzaiKingaku
                            ELSE 0
                        END
                        ,@mnyTanka
                        ,@mnyTanka_Hnb
                        ,@vcrProgId
                        ,@vcrSysDate_Long
                    )
                END
                ELSE
                BEGIN
                    /* 最新棚卸日の取得 */
                    SET @vcrSaishinTanaoroshibi = NULL
                    SELECT
                        @vcrSaishinTanaoroshibi = MAX(年月日)
                    FROM
                        G_棚卸F
                    WHERE
                        企業CD = @intKigyouCd
                        AND 店舗CD = @intTenpoCd
                        AND 部門CD = 0
                        AND 企業食材CD = @vcrSyokuzaiCd
                    IF @vcrSaishinTanaoroshibi IS NULL
                        SET @vcrSaishinTanaoroshibi = '1900/01/01'
    
                    /* 処理対象月最新棚卸日の取得 */
                    SELECT
                         @vcrTaisyouGetsudoHanni_From = 開始日
                        ,@vcrTaisyouGetsudoHanni_To = 終了日
                    FROM
                        dbo.fn_GetGetsudoHanni(@vcrTaisyouGetsudo,@intKessanbi,@intGetsudoFlg)
                
                    SET @vcrTaisyouTsuki_Saishin = NULL
                    SELECT
                        @vcrTaisyouTsuki_Saishin = MAX(年月日)
                    FROM
                        G_棚卸F
                    WHERE
                        企業CD = @intKigyouCd
                        AND 店舗CD = @intTenpoCd
                        AND 部門CD = 0
                        AND 企業食材CD = @vcrSyokuzaiCd
                        AND 年月日 BETWEEN @vcrTaisyouGetsudoHanni_From
                        AND @vcrTaisyouGetsudoHanni_To
                    IF @vcrTaisyouTsuki_Saishin IS NULL
                        SET @vcrTaisyouTsuki_Saishin = '1900/01/01'
    
                    /* 更新 */
                    UPDATE
                        G_在庫F
                    SET
                         現在庫数 =
                        CASE
                            WHEN @vcrSaishinTanaoroshibi < @vcrSyoribi THEN 現在庫数
                                - @mnySyokuzaiSuu
                            ELSE 現在庫数
                        END
                        ,現在庫金額 =
                        CASE
                            WHEN @vcrSaishinTanaoroshibi < @vcrSyoribi THEN 現在庫金額
                                - @mnySyokuzaiKingaku
                            ELSE 現在庫金額
                        END
                        ,当月売上出庫数 =
                        CASE
                            WHEN @intTsukiKbn = 0 THEN 当月売上出庫数 + @mnySyokuzaiSuu
                            ELSE 当月売上出庫数
                        END
                        ,当月売上出庫金額 =
                        CASE
                            WHEN @intTsukiKbn = 0 THEN 当月売上出庫金額 + @mnySyokuzaiKingaku
                            ELSE 当月売上出庫金額
                        END
                        ,当月棚卸出庫数 =
                        CASE
                            WHEN @vcrTaisyouTsuki_Saishin >= @vcrSyoribi AND @intTsukiKbn = 0 THEN
                                当月棚卸出庫数 - @mnySyokuzaiSuu
                            ELSE 当月棚卸出庫数
                        END
                        ,当月棚卸出庫金額 =
                        CASE
                            WHEN @vcrTaisyouTsuki_Saishin >= @vcrSyoribi AND @intTsukiKbn = 0 THEN
                                当月棚卸出庫金額 - @mnySyokuzaiKingaku
                            ELSE 当月棚卸出庫金額
                        END
                        ,翌月売上出庫数 =
                        CASE
                            WHEN @intTsukiKbn = 1 THEN 翌月売上出庫数 + @mnySyokuzaiSuu
                            ELSE 翌月売上出庫数
                        END
                        ,翌月売上出庫金額 =
                        CASE
                            WHEN @intTsukiKbn = 1 THEN 翌月売上出庫金額 + @mnySyokuzaiKingaku
                            ELSE 翌月売上出庫金額
                        END
                        ,翌月棚卸出庫数 =
                        CASE
                            WHEN (@intTsukiKbn = 0 AND @vcrTaisyouTsuki_Saishin < @vcrSyoribi
                                AND @vcrSyoribi <= @vcrSaishinTanaoroshibi)
                                OR (@intTsukiKbn = 1 AND @vcrSyoribi <= @vcrTaisyouTsuki_Saishin) THEN
                                翌月棚卸出庫数 - @mnySyokuzaiSuu
                            ELSE 翌月棚卸出庫数
                        END
                        ,翌月棚卸出庫金額 =
                        CASE
                            WHEN (@intTsukiKbn = 0 AND @vcrTaisyouTsuki_Saishin < @vcrSyoribi
                                AND @vcrSyoribi <= @vcrSaishinTanaoroshibi)
                                OR (@intTsukiKbn = 1 AND @vcrSyoribi <= @vcrTaisyouTsuki_Saishin) THEN
                                翌月棚卸出庫金額 - @mnySyokuzaiKingaku
                            ELSE 翌月棚卸出庫金額
                        END
                        ,ﾕｰｻﾞID = @vcrProgId
                        ,更新日付 = @vcrSysDate_Long
                    WHERE
                        企業CD = @intKigyouCd
                        AND 店舗CD = @intTenpoCD
                        AND 部門CD = 0
                        AND 企業食材CD = @vcrSyokuzaiCd
    
                END
    
                /* エラーチェック */
                IF @@Error <> 0
                BEGIN
                    /* ロールバック */
                    ROLLBACK TRANSACTION
    
                    /* ﾒｰﾙF登録 */
                    SET @vcrMessage = '在庫ファイルの更新に失敗しました(企業:' + @vcrKigyouNm
                        + ',店舗:' + @vcrTenpoNm + ',出庫日:' + @vcrSyoribi
                        + ',企業食材CD:' + @vcrSyokuzaiCd + ')'
                    INSERT INTO #ﾒｰﾙF (行番号,ﾒｯｾｰｼﾞ)VALUES(@intMailF_RowCnt,@vcrMessage)
                    SET @intMailF_RowCnt = @intMailF_RowCnt + 1
    
                    /* カーソルを閉じる--食材出庫(Group By 企業食材CD)-- */
                    Close csrSyokuzaiShukko
            
                    /* カーソルを削除--食材出庫(Group By 企業食材CD)-- */
                    DEALLOCATE csrSyokuzaiShukko
    
                    /* 次のデータへ */
                    GOTO NextTenpo
                END
    
                /* レコードデータの読込--食材出庫(Group By 企業食材CD)-- */
                FETCH NEXT FROM csrSyokuzaiShukko INTO
                    @vcrSyokuzaiCd,@mnySyokuzaiSuu,@mnySyokuzaiKingaku,@mnyTanka,@mnyTanka_Hnb
            END
    
            /* カーソルを閉じる--食材出庫(Group By 企業食材CD)-- */
            Close csrSyokuzaiShukko
    
            /* カーソルを削除--食材出庫(Group By 企業食材CD)-- */
            DEALLOCATE csrSyokuzaiShukko
    
            /* 売上出庫管理F更新 */
            SET @intWork = NULL
            SELECT
                @intWork = 企業CD
            FROM
                G_売上出庫管理F
            WHERE
                企業CD = @intKigyouCd
                AND 店舗CD = @intTenpoCD
    
            IF @intWork IS NULL
                INSERT INTO G_売上出庫管理F(
                     企業CD
                    ,店舗CD
                    ,売上日
                    ,ﾕｰｻﾞID
                    ,更新日付
                )VALUES(
                     @intKigyouCd
                    ,@intTenpoCD
                    ,@vcrSyoribi
                    ,@vcrProgId
                    ,@vcrSysDate_Long
                )
            ELSE
                UPDATE
                    G_売上出庫管理F
                SET
                     売上日 = @vcrSyoribi
                    ,ﾕｰｻﾞID = @vcrProgId
                    ,更新日付 = @vcrSysDate_Long
                WHERE
                    企業CD = @intKigyouCd
                    AND 店舗CD = @intTenpoCD
    
    
            /* ワークテーブル初期化 */
            DELETE FROM #食材出庫
    
            IF @@Error <> 0
            BEGIN
                /* ロールバック */
                ROLLBACK TRANSACTION
    
                /* ﾒｰﾙF登録 */
                SET @vcrMessage = 'ワークファイルの初期化に失敗しました(企業:' + @vcrKigyouNm
                    + ',店舗:' + @vcrTenpoNm + ',出庫日:' + @vcrSyoribi + ')'
                INSERT INTO #ﾒｰﾙF (行番号,ﾒｯｾｰｼﾞ)VALUES(@intMailF_RowCnt,@vcrMessage)
                SET @intMailF_RowCnt = @intMailF_RowCnt + 1
    
                /* 処理店舗数カウントアップ */
                SET @intErrorTenpoCount = @intErrorTenpoCount + 1
    
                /* 次のデータへ */
                GOTO NextTenpo
            END
    
            COMMIT TRANSACTION      /* コミット */
    
            /* 次の日へ */
            SET @vcrSyoribi = REPLACE(CONVERT(varchar,DATEADD(d,1,CONVERT(datetime,@vcrSyoribi)),120),'-','/')
    
        END
    
NextTenpo:
    
        /* 処理店舗数カウントアップ */
        SET @intTenpoCount = @intTenpoCount + 1
    
        /* 次レコードデータの読込--店舗マスタ-- */
        FETCH NEXT FROM csrTenpoM INTO
            @intGyoutaiCd,@intTenpoCd,@vcrTenpoNm
    
    END
    
    /* カーソルを閉じる--店舗マスタ-- */
    Close csrTenpoM
    
    /* カーソルを削除--店舗マスタ-- */
    DEALLOCATE csrTenpoM

NextKigyou:

    /* レコードデータの読込--企業マスタ-- */
    FETCH NEXT FROM csrKigyouM INTO
        @intKigyouCd,@vcrKigyouNm,@intTenpoSuu

END
    
/* カーソルを閉じる--企業マスタ-- */
Close csrKigyouM

/* カーソルを削除--企業マスタ-- */
DEALLOCATE csrKigyouM


/* バッチ終了時間の設定 */
SET @vcrEndTime = REPLACE(CONVERT(varchar(19),GETDATE(),120),'-','/')

/* ﾒｰﾙF登録 */
IF @intErrorTenpoCount = 0
BEGIN
    INSERT INTO #ﾒｰﾙF (行番号,ﾒｯｾｰｼﾞ)VALUES(0,'～売上出庫処理_結果報告～')
    INSERT INTO #ﾒｰﾙF (行番号,ﾒｯｾｰｼﾞ)VALUES(1,'正常終了')
    SET @vcrMessage = '処理開始時間:' + @vcrStartTime
    INSERT INTO #ﾒｰﾙF (行番号,ﾒｯｾｰｼﾞ)VALUES(2,@vcrMessage)
    SET @vcrMessage = '処理終了時間:' + @vcrEndTime
    INSERT INTO #ﾒｰﾙF (行番号,ﾒｯｾｰｼﾞ)VALUES(3,@vcrMessage)
END
ELSE
BEGIN
    INSERT INTO #ﾒｰﾙF (行番号,ﾒｯｾｰｼﾞ)VALUES(0,'～売上出庫処理_異常終了～')
    INSERT INTO #ﾒｰﾙF (行番号,ﾒｯｾｰｼﾞ)VALUES(1,'データ更新処理で以下のエラーが発生しました')
END

SET @vcrMessage = '更新対象店舗数:' + CONVERT(varchar(8),@intTenpoCount) + 
    '件 正常終了店舗件数:' + CONVERT(varchar(8),@intTenpoCount - @intErrorTenpoCount) + '件'
IF @intErrorTenpoCount <> 0
    SET @vcrMessage = @vcrMessage + ' エラー発生店舗件数:' + CONVERT(varchar(8),@intErrorTenpoCount) + '件'
INSERT INTO #ﾒｰﾙF (行番号,ﾒｯｾｰｼﾞ)VALUES(99999,@vcrMessage)

INSERT INTO L_ﾒｰﾙF(
     ProgramID
    ,ﾒｰﾙｱﾄﾞﾚｽ
    ,ﾌｧｲﾙ名
    ,行番号
    ,企業名
    ,営業所名
    ,ﾒｯｾｰｼﾞ
) SELECT
     @vcrProgId
    ,@vcrMailAddress
    ,''
    ,行番号
    ,''
    ,''
    ,ﾒｯｾｰｼﾞ
FROM
    #ﾒｰﾙF
ORDER BY
    行番号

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

