if exists (select * from dbo.sysobjects where id = object_id(N'[PG_ﾚｼﾋﾟ展開]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PG_ﾚｼﾋﾟ展開
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE PG_ﾚｼﾋﾟ展開
     @intKigyouCd int               /* 企業コード */
    ,@intGyoutaiCd int              /* 業態コード */
    ,@vcrMenuCd varchar(14)         /* メニューコード */
    ,@intMenuKbn int                /* メニュー区分 */
    ,@intSuuryou numeric(19,10)     /* 数量 */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: PG_ﾚｼﾋﾟ展開
//  版数　　: 001
//  機能概要: ﾚｼﾋﾟ展開を行い、結果を返す
//  引数　　: @intKigyouCd int           :企業コード
//  　　　　: @intGyoutaiCd int          :業態コード
//  　　　　: @vcrMenuCd varchar(14)     :メニューコード
//  　　　　: @intMenuKbn int            :メニュー区分
//  　　　　: @intSuuryou numeric(19,10) :数量
//  戻り値　: 結果レコードセット
//  備考　　:
//  更新履歴: 2002/03/27     Rev 1.0.0 by 田代
//          : Rev 12.5.23  ﾒﾆｭｰCD桁数(13→14)変更対応 by tamura
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       */
/*------------------*/
DECLARE @mnyTyouriBairitsuRuiseki numeric(19,10)    /* 調理倍率の累積 */
DECLARE @mnySiyouRitsuRuiseki numeric(19,10)        /* 廃棄率込みの使用率累積 */
                                           
DECLARE @intRetValue int                            /* 戻り値 */

/*------------------*/
/*       処理       */
/*------------------*/

/* 一時ファイル作成 */
CREATE TABLE #ﾚｼﾋﾟ展開(
     ﾒﾆｭｰCD varchar(14)
    ,企業食材CD varchar(13)
    ,数量 numeric(13,4)
    ,廃棄率込み数量 numeric(13,4)
)

/* 半製品の場合には廃棄率、調理倍率を取得 */
IF @intMenuKbn = 1
BEGIN
    SELECT
         @mnySiyouRitsuRuiseki = 1 + 廃棄率 / (100 - 廃棄率)
        ,@mnyTyouriBairitsuRuiseki = 調理倍率
    FROM
        M_企業食材
    WHERE
        企業CD = @intKigyouCd
        AND 企業食材CD = @vcrMenuCd
        AND 半製品区分 = 1
END
ELSE
BEGIN
    SET @mnyTyouriBairitsuRuiseki = 1
    SET @mnySiyouRitsuRuiseki = 1
END

/* ﾚｼﾋﾟ展開 */
EXEC @intRetValue = PG_ﾚｼﾋﾟ展開補助 @intKigyouCd,@intGyoutaiCd,@vcrMenuCd,@intMenuKbn
    ,@intSuuryou,0,@mnyTyouriBairitsuRuiseki,@mnySiyouRitsuRuiseki

IF @intRetValue <> 0
    RETURN -1

/* ﾒﾆｭｰCDを更新 */
UPDATE
    #ﾚｼﾋﾟ展開
SET
    ﾒﾆｭｰCD = @vcrMenuCd

IF @@Error <> 0
    RETURN -1

/* 結果を返す */
SELECT
     ﾒﾆｭｰCD
    ,企業食材CD
    ,ROUND(SUM(数量),3) AS 数量
    ,ROUND(SUM(廃棄率込み数量),3) AS 廃棄率込み数量
FROM
    #ﾚｼﾋﾟ展開
GROUP BY
    ﾒﾆｭｰCD,企業食材CD

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

