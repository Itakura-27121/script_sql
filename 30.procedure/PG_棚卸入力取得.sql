if exists (select * from dbo.sysobjects where id = object_id(N'[PG_棚卸入力取得]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PG_棚卸入力取得
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE PG_棚卸入力取得
     @intKigyouCd int               --企業CD
    ,@vcrTanaoroshibi varchar(10)   --棚卸日
    ,@intTenpoCd int                --店舗CD
    ,@intBumonCd int                --部門CD
    ,@intHattyuuBunruiCd int        --発注分類CD
    ,@intTourokuKbn int             --発注分類区分
    ,@intDaibunruiCd int            --大分類CD
    ,@intTyuubunruiCd int           --中分類CD
    ,@vcrSessionID varchar(20)      --ｾｯｼｮﾝID
    ,@vcrSysDate varchar(19)        --作成日時
    ,@intKensakuJyouken int         --検索条件
    ,@intKensakuJyouken2 int        --検索条件2
    ,@intRironchiHyoujiKbn int      --理論値表示区分
    ,@intMaxRow int                 --表示件数
                                    
AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: PG_棚卸入力取得
//  版数　　: 001
//  機能概要: 棚卸入力の対象データを取得
//  引数　　: @intKigyouCd int             企業CD
//  　　　　: @vcrTanaoroshibi varchar(10) 棚卸日
//  　　　　: @intTenpoCd int              店舗CD
//  　　　　: @intBumonCd int              部門CD
//  　　　　: @intHattyuuBunruiCd int      発注分類CD
//  　　　　: @intTourokuKbn int           発注分類区分
//  　　　　: @intDaibunruiCd int          大分類CD
//  　　　　: @intTyuubunruiCd int         中分類CD
//  　　　　: @vcrSessionID varchar(20)    ｾｯｼｮﾝID
//  　　　　: @vcrSysDate varchar(19)      作成日時
//  　　　　: @intRironchiHyoujiKbn int    理論値表示区分
//  　　　　: @intMaxRow int               表示件数
//  戻り値　:
//  備考　　:
//  更新履歴: 2002/04/15    Rev 1.0.0 by 田代
//  更新履歴: 2004/05/25    Rev 4.5.25 バグ修正 by 山村
//  更新履歴: 2004/09/23    Rev 4.9.23 表示件数をASPより取得するように変更 by 山村
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

DECLARE @vcrDaibunruiNm varchar(50)     --大分類名称
DECLARE @vcrTyuubunruiNm varchar(50)    --中分類名称
DECLARE @vcrSyokuzaiCd varchar(50)      --企業食材CD
DECLARE @intDaibunruiCd_Sv int          --大分類CD
DECLARE @intTyuubunruiCd_Sv int         --中分類CD
DECLARE @intRowCount int                --行数
--DECLARE @intMaxRow int                  --最大行数
DECLARE @intPageCount int               --ページ数
--SET @intMaxRow = 24
DECLARE @vcrDateFrom varchar(10)        --変動分計算対象範囲FROM
DECLARE @vcrGetsudo varchar(7)          --対象月度

DECLARE @vcrNengetsu varchar(7)         --年月
DECLARE @intKessanbi int                --決算日
DECLARE @intGetsudoFlg int              --月度ﾌﾗｸﾞ


/*------------------*/
/*       処理       */
/*------------------*/

    --ワークテーブルからデータを削除
    DELETE FROM
        WG_棚卸入力
    WHERE
        SESSIONID = @vcrSessionID
        AND 作成日時 = @vcrSysDate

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
        @vcrNengetsu = 締年月
    FROM
        M_在庫ｺﾝﾄﾛｰﾙ
    WHERE
        企業CD = @intKigyouCd
    
    IF @vcrNengetsu IS NULL OR @vcrNengetsu = ''
        --在庫締年月が存在しない場合はシステム日付-1ヶ月度を使用する
        SET @vcrNengetsu = dbo.fn_GetGetsudo(REPLACE(CONVERT(varchar(10),DateAdd(m,-1,GETDATE())
            ,120),'-','/'),@intKessanbi,@intGetsudoFlg)
    ELSE
        --在庫締年月が存在する場合は在庫締年月+1ヶ月を使用する
        SET @vcrNengetsu = REPLACE(CONVERT(varchar(7),DateAdd(m,1,CONVERT(datetime,@vcrNengetsu + '/01')),120),'-','/')
    
    --処理対象月最新棚卸日の取得
    SELECT
         @vcrDateFrom = 開始日
    FROM
        dbo.fn_GetGetsudoHanni(@vcrNengetsu,@intKessanbi,@intGetsudoFlg)

    --対象月度を取得
    SET @vcrGetsudo = dbo.fn_GetGetsudo(@vcrTanaoroshibi,@intKessanbi,@intGetsudoFlg)

    --ワークテーブルにデータ追加
    INSERT INTO WG_棚卸入力 (
         SESSIONID
        ,作成日時
        ,ﾚｺｰﾄﾞ区分
        ,処理区分
        ,大分類CD
        ,大分類名称
        ,中分類CD
        ,中分類名称
        ,企業食材CD
        ,企業食材名称
        ,年月
        ,単位名称
        ,理論在庫数
        ,棚卸数
        ,棚卸金額
        ,棚卸単価
        ,優先順位
        ,本部最終仕入単価
        ,PKEY
    )SELECT
         @vcrSessionID
        ,@vcrSysDate
        ,9
        ,CASE
            WHEN G_棚卸F.棚卸数 IS NULL THEN 1
            ELSE 0
        END
        ,VM_企業店舗食材.大分類CD
        ,M_大分類.大分類名称
        ,VM_企業店舗食材.中分類CD
        ,M_中分類.中分類名称
        ,VM_企業店舗食材.企業食材CD
        ,VM_企業店舗食材.企業食材名称
        ,ISNULL(G_在庫F.年月,'')
        ,M_単位.単位名称
        ,CASE
            WHEN @intRironchiHyoujiKbn = 1 THEN
                G_在庫F.前月末棚卸数 + 在庫変動Tbl.変動数量 - ISNULL(棚卸出庫Tbl.棚卸出庫数,0)
            ELSE NULL
        END 
        ,G_棚卸F.棚卸数
        ,ISNULL(G_棚卸F.棚卸金額,0)
        ,ISNULL(G_棚卸F.棚卸単価,ISNULL(
        CASE
        WHEN G_在庫F.年月 = @vcrGetsudo THEN G_在庫F.当月末最終仕入単価
        ELSE G_在庫F.翌月末最終仕入単価
        END,
        CASE
            WHEN VM_企業店舗食材.新仕入先開始日 > @vcrTanaoroshibi
                     AND VM_企業店舗食材.新単価開始日 > @vcrTanaoroshibi THEN VM_企業店舗食材.店舗旧売価
            WHEN VM_企業店舗食材.新仕入先開始日 > @vcrTanaoroshibi
                     AND VM_企業店舗食材.新単価開始日 <= @vcrTanaoroshibi THEN VM_企業店舗食材.店舗新売価
            WHEN VM_企業店舗食材.新仕入先開始日 <= @vcrTanaoroshibi
                     AND VM_企業店舗食材.新新単価開始日 > @vcrTanaoroshibi THEN VM_企業店舗食材.新店舗旧売価
            WHEN VM_企業店舗食材.新仕入先開始日 <= @vcrTanaoroshibi
                     AND VM_企業店舗食材.新新単価開始日 <= @vcrTanaoroshibi THEN VM_企業店舗食材.新店舗新売価
        END))
        ,ISNULL(VM_店舗ｵｰﾀﾞﾌﾞｯｸ.優先順位,9999)
        ,CASE
            WHEN VM_企業店舗食材.新仕入先開始日 > @vcrTanaoroshibi
                     AND VM_企業店舗食材.新単価開始日 > @vcrTanaoroshibi THEN VM_企業店舗食材.本部旧売価
            WHEN VM_企業店舗食材.新仕入先開始日 > @vcrTanaoroshibi
                     AND VM_企業店舗食材.新単価開始日 <= @vcrTanaoroshibi THEN VM_企業店舗食材.本部新売価
            WHEN VM_企業店舗食材.新仕入先開始日 <= @vcrTanaoroshibi
                     AND VM_企業店舗食材.新新単価開始日 > @vcrTanaoroshibi THEN VM_企業店舗食材.新本部旧売価
            WHEN VM_企業店舗食材.新仕入先開始日 <= @vcrTanaoroshibi
                     AND VM_企業店舗食材.新新単価開始日 <= @vcrTanaoroshibi THEN VM_企業店舗食材.新本部新売価
        END
        ,99999
    FROM (((((((
        VM_企業店舗食材
        LEFT JOIN
        (SELECT 店舗CD,部門CD FROM M_部門 WHERE 企業CD = @intKigyouCd
        UNION SELECT 店舗CD,0 AS 部門CD FROM M_店舗 WHERE 企業CD = @intKigyouCd
        ) AS M_部門
        ON VM_企業店舗食材.店舗CD = M_部門.店舗CD)
        LEFT JOIN G_在庫F
        ON (VM_企業店舗食材.企業CD = G_在庫F.企業CD
        AND VM_企業店舗食材.店舗CD = G_在庫F.店舗CD
        AND M_部門.部門CD = G_在庫F.部門CD
        AND VM_企業店舗食材.企業食材CD = G_在庫F.企業食材CD))
        LEFT JOIN VM_店舗ｵｰﾀﾞﾌﾞｯｸ
        ON (VM_企業店舗食材.企業CD = VM_店舗ｵｰﾀﾞﾌﾞｯｸ.企業CD
        AND VM_企業店舗食材.店舗CD = VM_店舗ｵｰﾀﾞﾌﾞｯｸ.店舗CD
        AND VM_企業店舗食材.企業食材CD = VM_店舗ｵｰﾀﾞﾌﾞｯｸ.食材CD))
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
            WHEN VM_企業店舗食材.新仕入先開始日 > @vcrTanaoroshibi THEN VM_企業店舗食材.単価単位
            ELSE VM_企業店舗食材.新単価単位
        END = M_単位.単位CD)
        LEFT JOIN G_棚卸F
        ON (G_在庫F.企業CD = G_棚卸F.企業CD
        AND G_在庫F.店舗CD = G_棚卸F.店舗CD
        AND G_在庫F.部門CD = G_棚卸F.部門CD
        AND G_在庫F.企業食材CD = G_棚卸F.企業食材CD
        AND G_棚卸F.年月日 = @vcrTanaoroshibi)
        LEFT JOIN dbo.fn_GetZaikoHendou(@intKigyouCd,@intTenpoCd,@intBumonCd,@vcrDateFrom,@vcrTanaoroshibi,'')
        AS 在庫変動Tbl ON G_在庫F.企業食材CD = 在庫変動Tbl.企業食材CD
        LEFT JOIN
        dbo.fn_GetTanaoroshiSyukko(@intKigyouCd,@intTenpoCd,@intBumonCd,@vcrDateFrom,@vcrTanaoroshibi)
        AS 棚卸出庫Tbl ON G_在庫F.企業食材CD = 棚卸出庫Tbl.企業食材CD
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
        AND ((G_棚卸F.棚卸数 IS NULL AND @intKensakuJyouken2 = 0)
        OR (G_棚卸F.棚卸数 IS NOT NULL AND @intKensakuJyouken2 = 1) OR @intKensakuJyouken2 = 2)


    --分類順の場合は見出し用のレコードを作製
    IF @intKensakuJyouken = 1
    BEGIN
        --カーソル定義
        DECLARE csrTenpoM CURSOR FOR
            SELECT
                 大分類CD
                ,大分類名称
                ,中分類CD
                ,中分類名称
                ,企業食材CD
            FROM
                WG_棚卸入力
            WHERE
                SESSIONID = @vcrSessionID
                AND 作成日時 = @vcrSysDate
            ORDER BY 大分類CD,中分類CD

        --カーソルを開く
        OPEN csrTenpoM
        
        --レコードデータの読込
        FETCH NEXT FROM csrTenpoM INTO
            @intDaibunruiCd,@vcrDaibunruiNm,@intTyuubunruiCd
            ,@vcrTyuubunruiNm,@vcrSyokuzaiCd
        
        SET @intDaibunruiCd_Sv = -1         --大分類CD
        SET @intTyuubunruiCd_Sv = -1        --中分類CD
        SET @intRowCount = 0                --行数
        SET @intPageCount = 1               --頁数

        --件数分繰り返す
        WHILE @@FETCH_STATUS <> -1
        BEGIN
            --先頭行、または大分類CDが変わった場合は大分類の見出しを作成
            IF @intRowCount = 0 OR @intDaibunruiCd <> @intDaibunruiCd_Sv
            BEGIN
                --見出し登録
                INSERT INTO WG_棚卸入力 (
                     SESSIONID
                    ,作成日時
                    ,ﾚｺｰﾄﾞ区分
                    ,処理区分
                    ,年月
                    ,大分類CD
                    ,大分類名称
                    ,中分類CD
                    ,中分類名称
                    ,企業食材CD
                    ,PKEY
                )VALUES(
                     @vcrSessionID
                    ,@vcrSysDate
                    ,1
                    ,0
                    ,''
                    ,@intDaibunruiCd
                    ,@vcrDaibunruiNm
                    ,@intTyuubunruiCd
                    ,@vcrTyuubunruiNm
                    ,@vcrSyokuzaiCd 
                    ,@intPageCount
                )
                --分類CDを保存
                SET @intDaibunruiCd_Sv = @intDaibunruiCd
                SET @intTyuubunruiCd_Sv = -1
            END
            
            --中分類CDが変わった場合は中分類の見出しを作成
            ELSE IF @intTyuubunruiCd <> @intTyuubunruiCd_Sv
            BEGIN
                --見出し登録
                INSERT INTO WG_棚卸入力 (
                     SESSIONID
                    ,作成日時
                    ,ﾚｺｰﾄﾞ区分
                    ,処理区分
                    ,年月
                    ,大分類CD
                    ,大分類名称
                    ,中分類CD
                    ,中分類名称
                    ,企業食材CD
                    ,PKEY
                )VALUES(
                     @vcrSessionID
                    ,@vcrSysDate
                    ,2
                    ,0
                    ,''
                    ,@intDaibunruiCd
                    ,@vcrDaibunruiNm
                    ,@intTyuubunruiCd
                    ,@vcrTyuubunruiNm
                    ,@vcrSyokuzaiCd 
                    ,@intPageCount
               )
                --分類CDを保存
                SET @intTyuubunruiCd_Sv = @intTyuubunruiCd
            END

            ELSE
            --明細行
            BEGIN
                --レコードデータの読込
                FETCH NEXT FROM csrTenpoM INTO
                    @intDaibunruiCd,@vcrDaibunruiNm,@intTyuubunruiCd
                    ,@vcrTyuubunruiNm,@vcrSyokuzaiCd
            END

            --行数カウントアップ
            SET @intRowCount = @intRowCount + 1
            IF @intRowCount >= @intMaxRow
                BEGIN
                    SET @intRowCount = 0
                    SET @intPageCount = @intPageCount + 1
                END
        END

        --カーソルを閉じる
        Close csrTenpoM
        
        --カーソルを削除
        DEALLOCATE csrTenpoM

    END

    IF @@error <> 0
        RETURN @@error

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

