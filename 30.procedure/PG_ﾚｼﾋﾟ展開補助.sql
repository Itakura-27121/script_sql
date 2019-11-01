if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PG_ﾚｼﾋﾟ展開補助]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PG_ﾚｼﾋﾟ展開補助]
GO


SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE PROCEDURE PG_ﾚｼﾋﾟ展開補助
     @intKigyouCd int                           /* 企業コード */
    ,@intGyoutaiCd int                          /* 業態コード */
    ,@vcrMenuCd varchar(14)                     /* メニューコード */
    ,@intMenuKbn int                            /* メニュー区分 */
    ,@intSuuryou numeric(19,10)                 /* 数量 */
    ,@intLevel int                              /* レシピ階層 */
    ,@mnyTyouriBairitsuRuiseki numeric(19,10)   /* 調理倍率の累積 */
    ,@mnySiyouRitsuRuiseki numeric(19,10)       /* 廃棄率込みの使用率累積 */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: PG_ﾚｼﾋﾟ展開補助
//  版数　　: 001
//  機能概要: ﾚｼﾋﾟ展開を行う
//  引数　　: @intKigyouCd int                :企業コード
//  　　　　: @intGyoutaiCd int               :業態コード
//  　　　　: @vcrMenuCd varchar(14)          :メニューコード
//  　　　　: @intMenuKbn int                 :メニュー区分
//  　　　　: @intSuuryou numeric(19,10)      :数量
//  　　　　: @intLevel int                   :レシピ階層
//  　　　　: @mnyTyouriBairitsuRuiseki numeric(19,10) :調理倍率の累積
//  　　　　: @mnySiyouRitsuRuiseki numeric(19,10)     :廃棄率込みの使用率累積
//  戻り値　:
//  備考　　:
//  更新履歴: 2002/03/28     Rev 1.0.0 by 田代
//          : Rev 12.5.23  ﾒﾆｭｰCD桁数(13→14)変更対応 by tamura
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       */
/*------------------*/
DECLARE @vcrSyokuzaiCd varchar(13)          /* 食材コード */
DECLARE @intHanseihinKbn int                /* 半製品区分 */
DECLARE @mnySiyouSuu numeric(19,10)         /* 使用数量 */
DECLARE @mnyHaikiRitsu numeric(19,10)       /* 廃棄率 */
DECLARE @mnyTyouriBairitsu numeric(19,10)   /* 調理倍率 */
DECLARE @mnySiyouRitsu numeric(19,10)       /* 使用率 */

DECLARE @intWork int                /* ワーク */

DECLARE @strCommand varchar(300)    /* コマンド */

/*------------------*/
/*       処理       */
/*------------------*/

/* 階層オーバー */
IF @intLevel > 3
    RETURN -1

/* カーソル定義 */
DECLARE csrRecipe CURSOR LOCAL FOR
    SELECT
         M_ﾚｼﾋﾟ.食材CD
        ,M_企業食材.半製品区分
        ,M_ﾚｼﾋﾟ.使用数量 * @intSuuryou
        ,M_企業食材.廃棄率
        ,M_企業食材.調理倍率
    FROM
        M_ﾚｼﾋﾟ INNER JOIN M_企業食材
        ON M_ﾚｼﾋﾟ.企業CD = M_企業食材.企業CD
        AND M_ﾚｼﾋﾟ.食材CD = M_企業食材.企業食材CD
    WHERE
        M_ﾚｼﾋﾟ.企業CD = @intKigyouCd
        AND M_ﾚｼﾋﾟ.業態CD = @intGyoutaiCD
        AND M_ﾚｼﾋﾟ.ﾒﾆｭｰCD = @vcrMenuCd
        AND M_ﾚｼﾋﾟ.ﾒﾆｭｰ区分 = @intMenuKbn

/* カーソルを開く */
OPEN csrRecipe

/* レコードデータの読込 */
FETCH NEXT FROM csrRecipe INTO
    @vcrSyokuzaiCd,@intHanseihinKbn,@mnySiyouSuu,@mnyHaikiRitsu,@mnyTyouriBairitsu

/* レシピマスタ未登録 */
IF @@FETCH_STATUS = -1
    RETURN -1

/* 件数分繰り返す */
WHILE @@FETCH_STATUS <> -1
BEGIN

    /* 調理倍率累積の計算 */
    SET @mnyTyouriBairitsu = @mnyTyouriBairitsuRuiseki * @mnyTyouriBairitsu
    /* 使用率累積の計算 */
    SET @mnySiyouRitsu = @mnySiyouRitsuRuiseki * (1 + @mnyHaikiRitsu /(100 - @mnyHaikiRitsu))

    IF @intHanseihinKbn = 0
    BEGIN
        /* 一時テーブルに登録 */
        INSERT INTO #ﾚｼﾋﾟ展開(
             企業食材CD
            ,数量
            ,廃棄率込み数量
        )VALUES(
             @vcrSyokuzaiCd
            ,CASE
                WHEN @mnyTyouriBairitsu = 0 THEN 0
                ELSE ROUND(@mnySiyouSuu / @mnyTyouriBairitsu,4)
             END
            ,CASE
                WHEN @mnyTyouriBairitsu = 0 THEN 0
                ELSE ROUND(@mnySiyouSuu * @mnySiyouRitsu / @mnyTyouriBairitsu,4)
             END
        )
    END
    ELSE
    BEGIN
        /* 半製品の場合は更にレシピ展開 */
        SET @intWork = @intLevel+1
        EXEC PG_ﾚｼﾋﾟ展開補助 @intKigyouCd,@intGyoutaiCd,@vcrSyokuzaiCd,1
            ,@mnySiyouSuu,@intWork,@mnyTyouriBairitsu,@mnySiyouRitsu

        IF @@Error <> 0
            RETURN -1
    END

    /* 次レコードデータの読込 */
    FETCH NEXT FROM csrRecipe INTO
        @vcrSyokuzaiCd,@intHanseihinKbn,@mnySiyouSuu,@mnyHaikiRitsu,@mnyTyouriBairitsu

END

/* カーソルを閉じる */
Close csrRecipe

/* カーソルを削除 */
DEALLOCATE csrRecipe



GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

