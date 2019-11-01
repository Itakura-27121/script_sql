if exists (select * from dbo.sysobjects where id = object_id(N'[fn_GetTanaoroshiSyukko]') and OBJECTPROPERTY(id, N'IsTableFunction') = 1)
DROP FUNCTION fn_GetTanaoroshiSyukko
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_GetTanaoroshiSyukko(
     @intKigyouCd int
    ,@intTenpoCd int
    ,@intBumonCd int
    ,@vcrDateFrom varchar(10)
    ,@vcrDateTo varchar(10)
)
RETURNS @GetTanaoroshiSyukko TABLE (
     企業食材CD varchar(13)
    ,棚卸出庫数 money
)
AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　 : fn_GetTanaoroshiSyukko
//  版数　　 : 001
//  機能概要 : 前回棚卸までの棚卸出庫数を取得
//  引数　　 : @intKigyouCd int         :企業CD    
//  　　　　 : @intTenpoCd int          :店舗CD 
//  　　　　 : @intBumonCd int          :部門CD
//  　　　　 : @vcrDateFrom varchar(10) :指定日(From)…在庫管理開始日
//  　　　　 : @vcrDateTo varchar(10)   :指定日(To)…棚卸日
//  戻り値　 : 開始日 varchar(10)
//  　　　　 : 終了日 varchar(10)
//  備考　　 :
//  更新履歴 : 2002/03/14 Rev 1.0.0 by 田代
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/
BEGIN
    DECLARE @vcrSyokuzaiCd varchar(13)  --企業食材CD
    DECLARE @vcrNengappi varchar(10)    --年月日
    DECLARE @mnyTanaoroshiSuu money     --棚卸数
                                                                                
    DECLARE csrTanaoroshi CURSOR LOCAL FOR
        SELECT 
             G_棚卸F_GRP.企業食材CD
            ,G_棚卸F_GRP.年月日
            ,G_棚卸F.棚卸数
        FROM
            (
            SELECT
                企業食材CD,MAX(年月日) AS 年月日
            FROM
                G_棚卸F
            WHERE
                企業CD = @intKigyouCd 
                AND 店舗CD = @intTenpoCd 
                AND 部門CD = @intBumonCd
                AND 年月日 >= @vcrDateFrom 
                AND 年月日 < @vcrDateTo
            GROUP BY
                企業食材CD
            ) AS G_棚卸F_GRP
            INNER JOIN 
            (
            SELECT
                企業食材CD,年月日,棚卸数
            FROM
                G_棚卸F
            WHERE
                企業CD = @intKigyouCd 
                AND 店舗CD = @intTenpoCd 
                AND 部門CD = @intBumonCd
            ) AS G_棚卸F
            ON (G_棚卸F_GRP.企業食材CD = G_棚卸F.企業食材CD
            AND G_棚卸F_GRP.年月日 = G_棚卸F.年月日)
        ORDER BY
            G_棚卸F_GRP.企業食材CD
    
    /* カーソルを開く */
    OPEN csrTanaoroshi
    
    /* レコードデータの読込 */
    FETCH NEXT FROM csrTanaoroshi INTO
        @vcrSyokuzaiCd,@vcrNengappi,@mnyTanaoroshiSuu
    
    /* 件数分繰り返す */
    WHILE @@FETCH_STATUS <> -1
    BEGIN
        INSERT INTO @GetTanaoroshiSyukko(
             企業食材CD
            ,棚卸出庫数
        )SELECT
             @vcrSyokuzaiCd
            ,G_在庫F.前月末棚卸数 + 在庫変動.変動数量 - @mnyTanaoroshiSuu
        FROM (
            SELECT
                企業食材CD,前月末棚卸数
            FROM
                G_在庫F
            WHERE
                企業CD = @intKigyouCd 
                AND 店舗CD = @intTenpoCd 
                AND 部門CD = @intBumonCd
                AND 企業食材CD = @vcrSyokuzaiCd
            ) AS G_在庫F
            INNER JOIN
            dbo.fn_GetZaikoHendou(@intKigyouCd,@intTenpoCd,@intBumonCd
                ,@vcrDateFrom,@vcrNengappi,@vcrSyokuzaiCd) AS 在庫変動
            ON G_在庫F.企業食材CD = 在庫変動.企業食材CD
    
        /* レコードデータの読込 */
        FETCH NEXT FROM csrTanaoroshi INTO
            @vcrSyokuzaiCd,@vcrNengappi,@mnyTanaoroshiSuu
    
    END
    
    /* カーソルを閉じる */
    Close csrTanaoroshi
    
    /* カーソルを削除 */
    DEALLOCATE csrTanaoroshi
    
    RETURN

END
