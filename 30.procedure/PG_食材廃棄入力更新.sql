if exists (select * from dbo.sysobjects where id = object_id(N'[PG_食材廃棄入力更新]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PG_食材廃棄入力更新
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

CREATE PROCEDURE PG_食材廃棄入力更新
	@ExeFlg 				int					/* 実行フラグ【0:登録 1:更新 2:削除】 */		
    ,@KigyoCd 				int              	/* 企業CD */
    ,@TenpoCd 				int               	/* 店舗CD */
    ,@BumonCd 				int               	/* 部門CD */
    ,@Haikibi 				varchar(10)  		/* 廃棄年月日 */
    ,@SyokuzaiCd 			varchar(13)  		/* 企業食材CD */
    ,@RiyuCd 				int  				/* 廃棄理由CD */
    ,@Suryo 				money  				/* 廃棄数量 */
    ,@Kingaku 				numeric(9,0)  		/* 廃棄金額 */
    ,@Tanka 				money  				/* 廃棄単価 */
    ,@Tanka_Hnb 			money  				/* 本部最終仕入単価 */
    ,@HaikiGetsudo 			varchar(7)  		/* 廃棄日の月度 */
    ,@UserID 				varchar(8)         	/* ﾕｰｻﾞID */
    ,@Update 				varchar(19)        	/* 更新日付 */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: PG_食材廃棄入力更新
//  版数　　: 001
//  機能概要: 食材廃棄F、在庫Fの更新
//  引数　　: @ExeFlg 				int					 実行フラグ【0:登録 1:更新 2:削除】 		
//  　　　　: @KigyoCd 				int              	 企業CD 
//  　　　　: @TenpoCd 				int               	 店舗CD 
//  　　　　: @BumonCd 				int               	 部門CD 
//  　　　　: @Haikibi 				varchar(10)  		 廃棄年月日 
//  　　　　: @SyokuzaiCd 			varchar(13)  		 企業食材CD 
//  　　　　: @RiyuCd 				int  				 廃棄理由CD 
//  　　　　: @Suryo 				money  				 廃棄数量 
//  　　　　: @Kingaku 				numeric(9,0)  		 廃棄金額 
//  　　　　: @Tanka 				money  				 廃棄単価 
//  　　　　: @Tanka_Hnb 			money  				 本部最終仕入単価 
//  　　　　: @HaikiGetsudo 		varchar(7)  		 廃棄日の月度 
//  　　　　: @UserID 				varchar(8)         	 ﾕｰｻﾞID 
//  　　　　: @Update 				varchar(19)        	 更新日付 
//  戻り値　:
//  備考　　:
//  更新履歴: 2002/02/12    Rev 1.0.0 by 中本
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       */
/*------------------*/
DECLARE @ShimeNengetsu 			varchar(7)		/* 締年月 */
DECLARE @ZaikoNengetsu 			varchar(7)		/* 在庫F年月 */
DECLARE @TsukiKbn 				int             /* 月区分 (0:当月,1:翌月) */
DECLARE @TanaYMD_Last			varchar(10)		/* 最新棚卸日 */
DECLARE @intKessanbi			int             /* 決算日 */
DECLARE @intGetsudoFlg			int             /* 月度フラグ */

DECLARE @monSuryo_Before 		money           /* ワーク廃棄数量 */
DECLARE @numKingaku_Before 		numeric(9,0)    /* ワーク廃棄金額 */
DECLARE @monWK_Suryo 			money           /* 廃棄数量 */
DECLARE @numWK_Kingaku 			numeric(9,0)    /* 廃棄金額 */
DECLARE @intWork				int				/* ワーク変数 */
DECLARE @intWork_Z				int				/* 在庫ワーク変数 */

DECLARE @vcrTanaYMD_TaisyoLast 	varchar(10)    	/* 処理対象月最新棚卸日 */
DECLARE @vcrHaikiGetsudo_From 	varchar(10)     /* 月度範囲(From) */
DECLARE @vcrHaikiGetsudo_To 	varchar(10)     /* 月度範囲(TO) */


/*------------------*/
/*       処理       */
/*------------------*/

/* M_企業より決算日を取得 */
SELECT
     @intKessanbi = 決算日
    ,@intGetsudoFlg = 月度ﾌﾗｸﾞ
FROM
    M_企業
WHERE
    企業CD = @KigyoCd

/* 在庫締年月を取得 */
SELECT
    @ShimeNengetsu = 締年月
FROM
    M_在庫ｺﾝﾄﾛｰﾙ
WHERE
    企業CD = @KigyoCd

/* 在庫ファイル存在チェック */
SET @intWork_Z = 0
SELECT
    @intWork_Z = COUNT(*)
   ,@ZaikoNengetsu = MAX(年月)
FROM
    G_在庫F
WHERE
    企業CD = @KigyoCd
    AND 店舗CD = @TenpoCd
    AND 部門CD = @BumonCd
    AND 企業食材CD = @SyokuzaiCd

IF @ShimeNengetsu IS NULL OR @ShimeNengetsu = ''
BEGIN
    /* 在庫締年月が存在しない場合 */
    IF @intWork_Z = 0 /* 在庫ファイルが存在しない場合はシステム日付-1ヶ月を使用する */
    	SET @ZaikoNengetsu = CONVERT(varchar(7),dbo.fn_GetGetsudo(REPLACE(CONVERT(varchar(10),DateAdd(m,-1,GETDATE()),120),'-','/'),@intKessanbi,@intGetsudoFlg))
END
ELSE
BEGIN
    /* 在庫締年月が存在する場合 */
    IF @intWork_Z = 0 /* 在庫ファイルが存在しない場合は在庫締年月+1ヶ月を使用する */
	    SET @ZaikoNengetsu = REPLACE(CONVERT(varchar(7),DateAdd(m,1,CONVERT(datetime,@ShimeNengetsu + '/01')),120),'-','/')
END

/* 廃棄年月の設定 */
IF @HaikiGetsudo = @ZaikoNengetsu
    SET @TsukiKbn = 0   	/* 当月 */
ELSE
	IF @HaikiGetsudo = REPLACE(CONVERT(varchar(7),DateAdd(m,1,CONVERT(datetime,@ZaikoNengetsu + '/01')),120),'-','/')
	    SET @TsukiKbn = 1   /* 翌月 */
	ELSE
		RETURN 2			/* 在庫管理期間外エラー */

/* 食材廃棄ファイル存在チェック */
SET @intWork = 0
SELECT
    @intWork = COUNT(企業食材CD)	
   ,@monSuryo_Before = ISNULL(SUM(廃棄数量),0)
   ,@numKingaku_Before = ISNULL(SUM(廃棄金額),0)
FROM
    G_食材廃棄F
WHERE 
	企業CD = @KigyoCd 
	AND 店舗CD = @TenpoCd

	AND 部門CD = @BumonCd
	AND 廃棄日 = @Haikibi 
	AND 廃棄区分 = 1 
	AND ﾒﾆｭｰ区分 = 2 

	AND ﾒﾆｭｰCD = 0 
	AND 企業食材CD = @SyokuzaiCd
	AND 廃棄理由CD = @RiyuCd

/* 重複エラー */
IF @ExeFlg = 0 AND @intWork <> 0 
	RETURN 1

/* トランザクション */
BEGIN TRANSACTION   

/* 食材廃棄ファイル更新 */
IF @intWork = 0
BEGIN   /* 存在しない */
    /* 登録 */
    INSERT INTO G_食材廃棄F(
 		企業CD
		,店舗CD
		,部門CD
		,廃棄日
		,廃棄区分
		,ﾒﾆｭｰ区分
		,ﾒﾆｭｰCD
		,企業食材CD
		,廃棄理由CD
		,廃棄数量
		,廃棄金額
		,廃棄単価
		,ﾕｰｻﾞID
		,更新日付
    )VALUES(
         @KigyoCd
        ,@TenpoCd
        ,@BumonCd
        ,@Haikibi
        ,1
		,2
		,0
        ,@SyokuzaiCd
        ,@RiyuCd
        ,@Suryo
		,@Kingaku
        ,@Tanka
        ,@UserID
        ,@Update
    )
END
ELSE
BEGIN   /* 存在する */
	IF @ExeFlg = 1
	BEGIN	/* 更新 */
	    UPDATE G_食材廃棄F
	    SET
	         廃棄数量 = @Suryo
	        ,廃棄金額 = @Kingaku
	        ,ﾕｰｻﾞID = @UserID
	        ,更新日付 = @Update
	    WHERE
			企業CD = @KigyoCd 
			AND 店舗CD = @TenpoCd
			AND 部門CD = @BumonCd
			AND 廃棄日 = @Haikibi 
			AND 廃棄区分 = 1 
			AND ﾒﾆｭｰ区分 = 2 
			AND ﾒﾆｭｰCD = 0 
			AND 企業食材CD = @SyokuzaiCd
			AND 廃棄理由CD = @RiyuCd
	END
	ELSE
	BEGIN	/* 削除 */
	    DELETE FROM G_食材廃棄F
	    WHERE
			企業CD = @KigyoCd 
			AND 店舗CD = @TenpoCd
			AND 部門CD = @BumonCd
			AND 廃棄日 = @Haikibi 
			AND 廃棄区分 = 1 
			AND ﾒﾆｭｰ区分 = 2 
			AND ﾒﾆｭｰCD = 0 
			AND 企業食材CD = @SyokuzaiCd
			AND 廃棄理由CD = @RiyuCd
	END
END

/* エラー時はロールバック */
IF @@error <> 0 GOTO Error_RollBack

/* 在庫ファイル更新 */
IF @intWork_Z = 0
BEGIN   /* 存在しない場合 */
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
	   ,当月食材廃棄数
	   ,当月食材廃棄金額
	   ,当月末最終仕入単価
	   ,当月末本部最終仕入単価
	   ,翌月食材廃棄数
	   ,翌月食材廃棄金額
	   ,翌月末最終仕入単価
	   ,翌月末本部最終仕入単価
	   ,ﾕｰｻﾞID
	   ,更新日付
	)VALUES(
        @KigyoCd
       ,@TenpoCd
       ,@BumonCd
       ,@SyokuzaiCd
       ,@ZaikoNengetsu
       ,(-@Suryo)
       ,(-@Kingaku)
       ,@Tanka
	   ,CASE
			WHEN @TsukiKbn = 0 THEN @Suryo
            ELSE 0
        END
       ,CASE
           	WHEN @TsukiKbn = 0 THEN @Kingaku
            ELSE 0
        END
       ,@Tanka
       ,@Tanka_Hnb
       ,CASE
            WHEN @TsukiKbn = 1 THEN @Suryo
            ELSE 0
        END
       ,CASE
            WHEN @TsukiKbn = 1 THEN @Kingaku
            ELSE 0
        END
       ,@Tanka
       ,@Tanka_Hnb
       ,@UserID
       ,@Update
    )
END
ELSE
BEGIN   /* 存在する場合 */

	/* 最新棚卸日の取得 */
	SET @TanaYMD_Last = '0000/00/00'
	SELECT
	    @TanaYMD_Last = ISNULL(MAX(年月日),'0000/00/00')
	FROM
	    G_棚卸F
	WHERE
	    企業CD = @KigyoCd
	    AND 店舗CD = @TenpoCd
	    AND 部門CD = @BumonCd
	    AND 企業食材CD = @SyokuzaiCd

    /* 処理対象期間の取得 */
    SELECT
         @vcrHaikiGetsudo_From = 開始日
        ,@vcrHaikiGetsudo_To = 終了日
    FROM
        dbo.fn_GetGetsudoHanni(@HaikiGetsudo,@intKessanbi,@intGetsudoFlg)

    /* 処理対象月最新棚卸日の取得 */
	SET @vcrTanaYMD_TaisyoLast = '0000/00/00'
    SELECT
        @vcrTanaYMD_TaisyoLast = ISNULL(MAX(年月日),'0000/00/00')
    FROM
        G_棚卸F
    WHERE
	    企業CD = @KigyoCd
	    AND 店舗CD = @TenpoCd
	    AND 部門CD = @BumonCd
	    AND 企業食材CD = @SyokuzaiCd
        AND 年月日 BETWEEN @vcrHaikiGetsudo_From
        AND @vcrHaikiGetsudo_To

	/* 更新用変数に値セット */
	IF @ExeFlg = 0
		BEGIN	/* 登録 */
			SET @monWK_Suryo = @Suryo
			SET @numWK_Kingaku = @Kingaku
		END
	ELSE
	BEGIN
		IF @ExeFlg = 1
		BEGIN	/* 更新 */
			SET @monWK_Suryo = @Suryo - @monSuryo_Before
			SET @numWK_Kingaku = @Kingaku - @numKingaku_Before
		END
		ELSE
		BEGIN	/* 削除 */
			SET @monWK_Suryo = (-@monSuryo_Before)
			SET @numWK_Kingaku = (-@numKingaku_Before)
		END
	END

	UPDATE G_在庫F
    SET
    	現在庫数 =
        CASE
        	WHEN @Haikibi > @TanaYMD_Last THEN 現在庫数 - @monWK_Suryo
            ELSE 現在庫数
        END
       ,現在庫金額 =
        CASE
        	WHEN @Haikibi > @TanaYMD_Last THEN 現在庫金額 - @numWK_Kingaku
            ELSE 現在庫金額
        END
       ,当月食材廃棄数 =
        CASE
        	WHEN @TsukiKbn = 0 THEN 当月食材廃棄数 + @monWK_Suryo
            ELSE 当月食材廃棄数
        END
       ,当月食材廃棄金額 =
        CASE
        	WHEN @TsukiKbn = 0 THEN 当月食材廃棄金額 + @numWK_Kingaku
            ELSE 当月食材廃棄金額
        END
       ,当月棚卸出庫数 = 
        CASE
        	WHEN (@Haikibi <= @vcrTanaYMD_TaisyoLast AND @TsukiKbn = 0) THEN 当月棚卸出庫数 - (@monWK_Suryo)
			ELSE 当月棚卸出庫数
		END
       ,当月棚卸出庫金額 = 
        CASE
        	WHEN (@Haikibi <= @vcrTanaYMD_TaisyoLast AND @TsukiKbn = 0) THEN 当月棚卸出庫金額 - (@numWK_Kingaku)
			ELSE 当月棚卸出庫金額
		END

       ,翌月食材廃棄数 =
        CASE
        	WHEN @TsukiKbn = 1 THEN 翌月食材廃棄数 + @monWK_Suryo
            ELSE 翌月食材廃棄数
        END
       ,翌月食材廃棄金額 =
        CASE
        	WHEN @TsukiKbn = 1 THEN 翌月食材廃棄金額 + @numWK_Kingaku
            ELSE 翌月食材廃棄金額
        END
       ,翌月棚卸出庫数 = 
        CASE
        	WHEN (@Haikibi <= @TanaYMD_Last) AND ((@TsukiKbn = 1) OR (@vcrTanaYMD_TaisyoLast = '0000/00/00' AND @TsukiKbn = 0)) THEN 翌月棚卸出庫数 - (@monWK_Suryo)
			ELSE 翌月棚卸出庫数
		END
       ,翌月棚卸出庫金額 = 
        CASE
        	WHEN (@Haikibi <= @TanaYMD_Last) AND ((@TsukiKbn = 1) OR (@vcrTanaYMD_TaisyoLast = '0000/00/00' AND @TsukiKbn = 0)) THEN 翌月棚卸出庫金額 - (@numWK_Kingaku)
			ELSE 翌月棚卸出庫金額
		END
       ,ﾕｰｻﾞID = @UserID
       ,更新日付 = @Update
        WHERE
		    企業CD = @KigyoCd
		    AND 店舗CD = @TenpoCd
		    AND 部門CD = @BumonCd
		    AND 企業食材CD = @SyokuzaiCd
END

/* エラー時はロールバック */
IF @@error <> 0 GOTO Error_RollBack

/* コミット */
COMMIT TRANSACTION      
RETURN 0

/* エラー時処理 */
Error_RollBack:
	/* ロールバック */
    ROLLBACK TRANSACTION    
    RETURN -1

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

