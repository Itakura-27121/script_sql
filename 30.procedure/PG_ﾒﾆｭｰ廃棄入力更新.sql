if exists (select * from dbo.sysobjects where id = object_id(N'[PG_ﾒﾆｭｰ廃棄入力更新]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PG_ﾒﾆｭｰ廃棄入力更新
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE PG_ﾒﾆｭｰ廃棄入力更新
	@ExeFlg 				int					/* 実行フラグ【0:登録 1:更新 2:削除】 */		
    ,@KigyoCd 				int              	/* 企業CD */
    ,@TenpoCd 				int               	/* 店舗CD */
    ,@GyotaiCd 				int               	/* 業態CD */
    ,@BumonCd 				int               	/* 部門CD */
    ,@Haikibi 				varchar(10)  		/* 廃棄年月日 */
    ,@MenuKbn 				int  				/* ﾒﾆｭｰ区分 */
    ,@MenuCd 				varchar(14)  		/* ﾒﾆｭｰCD */
    ,@RiyuCd 				int  				/* 廃棄理由CD */
    ,@Suryo 				money  				/* 廃棄数量 */
    ,@HaikiGetsudo 			varchar(7)  		/* 廃棄日の月度 */
    ,@UserID 				varchar(8)         	/* ﾕｰｻﾞID */
    ,@Update 				varchar(19)        	/* 更新日付 */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: PG_ﾒﾆｭｰ廃棄入力更新
//  版数　　: 001
//  機能概要: 食材廃棄F、在庫Fの更新
//  引数　　: @ExeFlg 				int					 実行フラグ【0:登録 1:更新 2:削除】 		
//  　　　　: @KigyoCd 				int              	 企業CD 
//  　　　　: @TenpoCd 				int               	 店舗CD 
//  　　　　: @GyotaiCd 			int               	 業態CD 
//  　　　　: @BumonCd 				int               	 部門CD 
//  　　　　: @Haikibi 				varchar(10)  		 廃棄年月日 
//  　　　　: @MenuKbn 				int  		 		 ﾒﾆｭｰ区分 
//  　　　　: @MenuCd 				varchar(14)  		 ﾒﾆｭｰCD 
//  　　　　: @RiyuCd 				int  				 廃棄理由CD 
//  　　　　: @Suryo 				money  				 廃棄数量 
//  　　　　: @HaikiGetsudo 		varchar(7)  		 廃棄日の月度 
//  　　　　: @UserID 				varchar(8)         	 ﾕｰｻﾞID 
//  　　　　: @Update 				varchar(19)        	 更新日付 
//  戻り値　:
//  備考　　:
//  更新履歴: 2002/02/12    Rev 1.0.0 by 中本
//          : Rev 12.5.23  ﾒﾆｭｰCD桁数(13→14)変更対応 by tamura
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       */
/*------------------*/
DECLARE @ShimeNengetsu 			varchar(7)		/* 締年月 */
DECLARE @ZaikoNengetsu 			varchar(7)		/* 在庫F年月 */
DECLARE @TsukiKbn 				int             /* 月区分 (0:当月,1:翌月) */
DECLARE @vcrTanaYMD_Last		varchar(10)		/* 最新棚卸日 */
DECLARE @intKessanbi			int             /* 決算日 */
DECLARE @intGetsudoFlg			int             /* 月度フラグ */

DECLARE @mnyWK_Suryo 			money           /* 廃棄数量 */
DECLARE @numWK_Kingaku 			numeric(9,0)    /* 廃棄金額 */
DECLARE @intWork				int				/* ワーク変数 */
DECLARE @intWork_Z				int				/* 在庫ワーク変数 */
DECLARE @intRetValue int                        /* 戻り値 */

DECLARE @vcrTanaYMD_TaisyoLast 	varchar(10)    	/* 処理対象月最新棚卸日 */
DECLARE @vcrHaikiGetsudo_From 	varchar(10)     /* 月度範囲(From) */
DECLARE @vcrHaikiGetsudo_To 	varchar(10)     /* 月度範囲(TO) */

DECLARE @vcrMenuCd 				varchar(14)     /* ﾒﾆｭｰCD */
DECLARE @vcrSyokuzaiCd 			varchar(13)     /* 企業食材CD */
DECLARE @mnySyokuzaiSu 			money           /* 数量 */
DECLARE @mnyTanka 				money           /* 単価 */
DECLARE @mnyTanka_Hnb 			money           /* 本部最終仕入単価 */

DECLARE @monOldSyoku_Su 		money           /* ワーク廃棄数量 */
DECLARE @monOldSyoku_Kin 		money           /* ワーク廃棄金額 */
DECLARE @monOldSyoku_Tanka 		money           /* ワーク廃棄単価 */

DECLARE @intError 				int             /* エラーCD */

/* 一時ファイル作成 */
CREATE TABLE #食材廃棄(
     ﾒﾆｭｰCD 		varchar(14)
    ,企業食材CD 	varchar(13)
    ,数量 			money
    ,廃棄率込み数量 money
)

/*------------------*/
/*       処理       */
/*------------------*/
/* エラーCD初期化 */
SET @intError = -1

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

/* ﾒﾆｭｰ廃棄ファイル存在チェック */
SET @intWork = 0
SELECT
    @intWork = COUNT(ﾒﾆｭｰCD)
FROM
    G_ﾒﾆｭｰ廃棄F
WHERE 
	企業CD = @KigyoCd 
	AND 店舗CD = @TenpoCd
	AND 部門CD = @BumonCd
	AND 廃棄日 = @Haikibi 
	AND ﾒﾆｭｰ区分 = @MenuKbn 
	AND ﾒﾆｭｰCD = @MenuCd 
	AND 廃棄理由CD = @RiyuCd

/* 重複エラー */
IF @ExeFlg = 0 AND @intWork <> 0 
	RETURN 2

/* トランザクション */
BEGIN TRANSACTION   

/* ----------------------------------------------------------------------------------------------------------- */
/* ﾒﾆｭｰ廃棄ファイル更新 */
/* ----------------------------------------------------------------------------------------------------------- */

IF @intWork = 0
BEGIN   /* 存在しない */
    /* 登録 */
    INSERT INTO G_ﾒﾆｭｰ廃棄F(
 		企業CD
		,店舗CD
		,部門CD
		,廃棄日
		,ﾒﾆｭｰ区分
		,ﾒﾆｭｰCD
		,廃棄理由CD
		,廃棄数量
		,ﾕｰｻﾞID
		,更新日付
    )VALUES(
         @KigyoCd
        ,@TenpoCd
        ,@BumonCd
        ,@Haikibi
        ,@MenuKbn
		,@MenuCd
        ,@RiyuCd
        ,@Suryo
        ,@UserID
        ,@Update
    )
END
ELSE
BEGIN   /* 存在する */
	IF @ExeFlg = 1
	BEGIN	/* 更新 */
	    UPDATE G_ﾒﾆｭｰ廃棄F
	    SET
	         廃棄数量 = @Suryo
	        ,ﾕｰｻﾞID = @UserID
	        ,更新日付 = @Update
	    WHERE
			企業CD = @KigyoCd 
			AND 店舗CD = @TenpoCd
			AND 部門CD = @BumonCd
			AND 廃棄日 = @Haikibi 
			AND ﾒﾆｭｰ区分 = @MenuKbn 
			AND ﾒﾆｭｰCD = @MenuCd 
			AND 廃棄理由CD = @RiyuCd
	END
	ELSE
	BEGIN	/* 削除 */
	    DELETE FROM G_ﾒﾆｭｰ廃棄F
	    WHERE
			企業CD = @KigyoCd 
			AND 店舗CD = @TenpoCd
			AND 部門CD = @BumonCd
			AND 廃棄日 = @Haikibi 
			AND ﾒﾆｭｰ区分 = @MenuKbn 
			AND ﾒﾆｭｰCD = @MenuCd 
			AND 廃棄理由CD = @RiyuCd
	END
END

/* エラー時はロールバック */
IF @@error <> 0 GOTO Error_RollBack  

/* 食材廃棄用レシピ展開 */
INSERT INTO #食材廃棄
EXEC @intRetValue = PG_ﾚｼﾋﾟ展開
     @KigyoCd,@GyotaiCd,@MenuCd,@MenuKbn,@Suryo

IF @intRetValue <> 0 GOTO Error_RollBack  

/* カーソル定義--食材廃棄-- */
DECLARE csrSyokuzaiHaiki CURSOR FOR
SELECT
	#食材廃棄.企業食材CD
   ,SUM(#食材廃棄.廃棄率込み数量)
   ,ISNULL((CASE WHEN @HaikiGetsudo = G_在庫F.年月 THEN 当月末最終仕入単価 ELSE 翌月末最終仕入単価 END),
    CASE
    	WHEN @Haikibi < VM_企業店舗食材.新仕入先開始日 THEN
    		CASE
    			WHEN @Haikibi < VM_企業店舗食材.新単価開始日 THEN VM_企業店舗食材.店舗旧売価
                            									ELSE VM_企業店舗食材.店舗新売価
        	END
        ELSE
        	CASE
            	WHEN @Haikibi < VM_企業店舗食材.新単価開始日 THEN VM_企業店舗食材.新店舗旧売価
                 	           									ELSE VM_企業店舗食材.新店舗新売価
            END
    END) AS 単価
   ,ISNULL((CASE WHEN @HaikiGetsudo = G_在庫F.年月 THEN 当月末本部最終仕入単価 ELSE 翌月末本部最終仕入単価 END),
    CASE
    	WHEN @Haikibi < VM_企業店舗食材.新仕入先開始日 THEN
    		CASE
    			WHEN @Haikibi < VM_企業店舗食材.新単価開始日 THEN VM_企業店舗食材.本部旧売価
                            									ELSE VM_企業店舗食材.本部新売価
        	END
        ELSE
        	CASE
            	WHEN @Haikibi < VM_企業店舗食材.新単価開始日 THEN VM_企業店舗食材.新本部旧売価
                 	           									ELSE VM_企業店舗食材.新本部新売価
            END
    END) AS 本部単価
    FROM
    	(#食材廃棄 INNER JOIN VM_企業店舗食材
          ON #食材廃棄.企業食材CD = VM_企業店舗食材.企業食材CD)
          LEFT JOIN G_在庫F
          ON (VM_企業店舗食材.企業CD = G_在庫F.企業CD
          AND VM_企業店舗食材.店舗CD = G_在庫F.店舗CD
          AND (G_在庫F.部門CD = @BumonCd)
          AND VM_企業店舗食材.企業食材CD = G_在庫F.企業食材CD)
    WHERE
          VM_企業店舗食材.企業CD = @KigyoCd
          AND VM_企業店舗食材.店舗CD = @TenpoCd
    GROUP BY
		#食材廃棄.企業食材CD
        ,ISNULL((CASE WHEN @HaikiGetsudo = G_在庫F.年月 THEN 当月末最終仕入単価 ELSE 翌月末最終仕入単価 END),
		CASE
			WHEN @Haikibi < VM_企業店舗食材.新仕入先開始日 THEN
		CASE
			WHEN @Haikibi < VM_企業店舗食材.新単価開始日 THEN
				VM_企業店舗食材.店舗旧売価
			ELSE VM_企業店舗食材.店舗新売価 END
        ELSE
        	CASE
            	WHEN @Haikibi < VM_企業店舗食材.新単価開始日 THEN
                	VM_企業店舗食材.新店舗旧売価
                ELSE VM_企業店舗食材.新店舗新売価 END
            END)
        ,ISNULL((CASE WHEN @HaikiGetsudo = G_在庫F.年月 THEN 当月末本部最終仕入単価 ELSE 翌月末本部最終仕入単価 END),
		CASE
			WHEN @Haikibi < VM_企業店舗食材.新仕入先開始日 THEN
		CASE
			WHEN @Haikibi < VM_企業店舗食材.新単価開始日 THEN
				VM_企業店舗食材.本部旧売価
			ELSE VM_企業店舗食材.本部新売価 END
        ELSE
        	CASE
            	WHEN @Haikibi < VM_企業店舗食材.新単価開始日 THEN
                	VM_企業店舗食材.新本部旧売価
                ELSE VM_企業店舗食材.新本部新売価 END
            END)


/* カーソルを開く--食材廃棄-- */
OPEN csrSyokuzaiHaiki

/* レコードデータの読込--食材廃棄-- */
FETCH NEXT FROM csrSyokuzaiHaiki INTO
@vcrSyokuzaiCd,@mnySyokuzaiSu,@mnyTanka,@mnyTanka_Hnb

/* ----------------------------------------------------------------------------------------------------------- */
/* 食材廃棄ファイル・在庫ファイル更新 																		   */
/* ----------------------------------------------------------------------------------------------------------- */

/* 件数分繰り返す */
WHILE @@FETCH_STATUS <> -1
BEGIN
/* 食材廃棄ファイル存在チェック */
	SET @intWork = 0
	SET @monOldSyoku_Su = 0
	SET @monOldSyoku_Kin = 0
	SET @monOldSyoku_Tanka = 0
	SELECT
	    @intWork = COUNT(企業食材CD)
	   ,@monOldSyoku_Su = SUM(廃棄数量)	
	   ,@monOldSyoku_Kin = SUM(廃棄金額)	
	   ,@monOldSyoku_Tanka = SUM(廃棄単価)	
	FROM
	    G_食材廃棄F
	WHERE 
		企業CD = @KigyoCd 
		AND 店舗CD = @TenpoCd
		AND 部門CD = @BumonCd
		AND 廃棄日 = @Haikibi 
		AND 廃棄区分 = 0 
		AND ﾒﾆｭｰ区分 = @MenuKbn 
		AND ﾒﾆｭｰCD = @MenuCd 
		AND 企業食材CD = @vcrSyokuzaiCd
		AND 廃棄理由CD = @RiyuCd
		
	/* 重複エラー */
	IF @ExeFlg = 0 AND @intWork <> 0 GOTO Error_RollBack 

/* オーバーフローチェック */
	SET @intError = 4	
	IF ROUND(@mnySyokuzaiSu,3) > 9999999.999 GOTO Error_RollBack						/* 廃棄数量 */
	IF @intWork = 0
	BEGIN   /* 登録時 */
		IF @mnyTanka > 9999999.99 GOTO Error_RollBack 									/* 廃棄単価 */ 
		IF ROUND(@mnyTanka * @mnySyokuzaiSu,0) > 99999999 GOTO Error_RollBack 			/* 廃棄金額 */	
	END
	ELSE
	BEGIN   /* 更新時 */
		IF @monOldSyoku_Tanka > 9999999.99 GOTO Error_RollBack 							/* 廃棄単価 */ 
		IF ROUND(@monOldSyoku_Tanka * @mnySyokuzaiSu,0) > 99999999 GOTO Error_RollBack 	/* 廃棄金額 */
	END

	SET @intError = -1	
	/* ----------------------------------------------------------------------------------------------------------- */
	/* 食材廃棄ファイル更新 																					   */
	/* ----------------------------------------------------------------------------------------------------------- */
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
	        ,0
			,@MenuKbn
			,@MenuCd
	        ,@vcrSyokuzaiCd
	        ,@RiyuCd
	        ,ROUND(@mnySyokuzaiSu,3)
			,ROUND(@mnyTanka * @mnySyokuzaiSu,0)
	        ,@mnyTanka
	        ,@UserID
	        ,@Update
	    )
		
		/* 在庫ファイル更新用変数 */
		SET @mnyWK_Suryo = ROUND(@mnySyokuzaiSu,3)
		SET @numWK_Kingaku = ROUND(@mnyTanka * @mnySyokuzaiSu,0)
	END
	ELSE
	BEGIN   /* 存在する */
		IF @ExeFlg = 1
		BEGIN	/* 更新 */
		    UPDATE G_食材廃棄F
		    SET
		         廃棄数量 = ROUND(@mnySyokuzaiSu,3)
		        ,廃棄金額 = ROUND(@monOldSyoku_Tanka * @mnySyokuzaiSu,0)
		        ,ﾕｰｻﾞID = @UserID
		        ,更新日付 = @Update
		    WHERE
				企業CD = @KigyoCd 
				AND 店舗CD = @TenpoCd
				AND 部門CD = @BumonCd
				AND 廃棄日 = @Haikibi 
				AND 廃棄区分 = 0 
				AND ﾒﾆｭｰ区分 = @MenuKbn 
				AND ﾒﾆｭｰCD = @MenuCd 
				AND 企業食材CD = @vcrSyokuzaiCd
				AND 廃棄理由CD = @RiyuCd

			/* 在庫ファイル更新用変数 */
			SET @mnyWK_Suryo = ROUND(@mnySyokuzaiSu,3) - @monOldSyoku_Su
			SET @numWK_Kingaku = ROUND(@monOldSyoku_Tanka * @mnySyokuzaiSu,0) - @monOldSyoku_Kin
		END
		ELSE
		BEGIN	/* 削除 */
		    DELETE FROM G_食材廃棄F
		    WHERE
				企業CD = @KigyoCd 
				AND 店舗CD = @TenpoCd
				AND 部門CD = @BumonCd
				AND 廃棄日 = @Haikibi 
				AND 廃棄区分 = 0 
				AND ﾒﾆｭｰ区分 = @MenuKbn 
				AND ﾒﾆｭｰCD = @MenuCd 
				AND 企業食材CD = @vcrSyokuzaiCd
				AND 廃棄理由CD = @RiyuCd

			/* 在庫ファイル更新用変数 */
			SET @mnyWK_Suryo = @monOldSyoku_Su
			SET @numWK_Kingaku = @monOldSyoku_Kin

		END
	END

	/* エラー時はロールバック */
	IF @@error <> 0 GOTO Error_RollBack 

	/* ----------------------------------------------------------------------------------------------------------- */
	/* 在庫ファイル更新 																					       */
	/* ----------------------------------------------------------------------------------------------------------- */

	/* 在庫ファイル存在チェック */
	SET @intWork_Z = 0
	SET @ZaikoNengetsu = 0
	SELECT
	    @intWork_Z = COUNT(*)
	   ,@ZaikoNengetsu = MAX(年月)
	FROM
	    G_在庫F
	WHERE
	    企業CD = @KigyoCd
	    AND 店舗CD = @TenpoCd
	    AND 部門CD = @BumonCd
	    AND 企業食材CD = @vcrSyokuzaiCd

	IF @ShimeNengetsu IS NULL OR @ShimeNengetsu = ''
	BEGIN
		/* 在庫締年月が存在しない場合 */
	    IF @intWork_Z = 0
			/* 在庫ファイルが存在しない場合はシステム日付-1ヶ月を使用する */
		    SET @ZaikoNengetsu = CONVERT(varchar(7),dbo.fn_GetGetsudo(REPLACE(CONVERT(varchar(10),DateAdd(m,-1,GETDATE()),120),'-','/'),@intKessanbi,@intGetsudoFlg))
	END
	ELSE
	BEGIN
		/* 在庫締年月が存在する場合 */
	    IF @intWork_Z = 0
		    /* 在庫締年月が存在する場合は在庫締年月+1ヶ月を使用する */
		    SET @ZaikoNengetsu = REPLACE(CONVERT(varchar(7),DateAdd(m,1,CONVERT(datetime,@ShimeNengetsu + '/01')),120),'-','/')
	END
	
	/* 廃棄年月の設定 */
	SET @intError = 3	
	IF @HaikiGetsudo = @ZaikoNengetsu
	    SET @TsukiKbn = 0   	/* 当月 */
	ELSE
		IF @HaikiGetsudo = REPLACE(CONVERT(varchar(7),DateAdd(m,1,CONVERT(datetime,@ZaikoNengetsu + '/01')),120),'-','/')
		    SET @TsukiKbn = 1   /* 翌月 */
		ELSE 	
			GOTO Error_RollBack	/* 在庫管理期間外エラー */
	SET @intError = -1	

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
		   ,当月ﾒﾆｭｰ廃棄数
		   ,当月ﾒﾆｭｰ廃棄金額
		   ,当月末最終仕入単価
		   ,当月末本部最終仕入単価
		   ,翌月ﾒﾆｭｰ廃棄数
		   ,翌月ﾒﾆｭｰ廃棄金額
		   ,翌月末最終仕入単価
		   ,翌月末本部最終仕入単価
		   ,ﾕｰｻﾞID
		   ,更新日付
		)VALUES(
	        @KigyoCd
	       ,@TenpoCd
	       ,@BumonCd
	       ,@vcrSyokuzaiCd
	       ,@ZaikoNengetsu
	       ,(-@mnyWK_Suryo)
	       ,(-@numWK_Kingaku)
	       ,@mnyTanka
		   ,CASE
				WHEN @TsukiKbn = 0 THEN @mnyWK_Suryo
	            ELSE 0
	        END
	       ,CASE
	           	WHEN @TsukiKbn = 0 THEN @numWK_Kingaku
	            ELSE 0
	        END
	       ,@mnyTanka
	       ,@mnyTanka_Hnb
	       ,CASE
	            WHEN @TsukiKbn = 1 THEN @mnyWK_Suryo
	            ELSE 0
	        END
	       ,CASE
	            WHEN @TsukiKbn = 1 THEN @numWK_Kingaku
	            ELSE 0
	        END
	       ,@mnyTanka
	       ,@mnyTanka_Hnb
	       ,@UserID
	       ,@Update
	    )
	END
	ELSE
	BEGIN   /* 存在する場合 */
	
		/* 最新棚卸日の取得 */
		SET @vcrTanaYMD_Last = '0000/00/00'
		SELECT
		    @vcrTanaYMD_Last = ISNULL(MAX(年月日),'0000/00/00')
		FROM
		    G_棚卸F
		WHERE
		    企業CD = @KigyoCd
		    AND 店舗CD = @TenpoCd
		    AND 部門CD = @BumonCd
		    AND 企業食材CD = @vcrSyokuzaiCd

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
		    AND 企業食材CD = @vcrSyokuzaiCd
	        AND 年月日 BETWEEN @vcrHaikiGetsudo_From
	        AND @vcrHaikiGetsudo_To
	
		/* 更新用変数に値セット */
		IF @ExeFlg = 2
		BEGIN	/* 削除時 */
			SET @mnyWK_Suryo = -@mnyWK_Suryo 
			SET @numWK_Kingaku = -@numWK_Kingaku
		END
		ELSE
		BEGIN	/* 登録、更新時 */
			SET @mnyWK_Suryo = @mnyWK_Suryo
			SET @numWK_Kingaku = @numWK_Kingaku
		END
		
		UPDATE G_在庫F
	    SET
	    	現在庫数 =
	        CASE
	        	WHEN @Haikibi > @vcrTanaYMD_Last THEN 現在庫数 - @mnyWK_Suryo
	            ELSE 現在庫数
	        END
	       ,現在庫金額 =
	        CASE
	        	WHEN @Haikibi > @vcrTanaYMD_Last THEN 現在庫金額 - @numWK_Kingaku
	            ELSE 現在庫金額
	        END
	       ,当月ﾒﾆｭｰ廃棄数 =
	        CASE
	        	WHEN @TsukiKbn = 0 THEN 当月ﾒﾆｭｰ廃棄数 + @mnyWK_Suryo
	            ELSE 当月ﾒﾆｭｰ廃棄数
	        END
	       ,当月ﾒﾆｭｰ廃棄金額 =
	        CASE
	        	WHEN @TsukiKbn = 0 THEN 当月ﾒﾆｭｰ廃棄金額 + @numWK_Kingaku
	            ELSE 当月ﾒﾆｭｰ廃棄金額
	        END
	       ,当月棚卸出庫数 = 
	        CASE
	        	WHEN (@Haikibi <= @vcrTanaYMD_TaisyoLast AND @TsukiKbn = 0) THEN 当月棚卸出庫数 - (@mnyWK_Suryo)
				ELSE 当月棚卸出庫数
			END
	       ,当月棚卸出庫金額 = 
	        CASE
	        	WHEN (@Haikibi <= @vcrTanaYMD_TaisyoLast AND @TsukiKbn = 0) THEN 当月棚卸出庫金額 - (@numWK_Kingaku)
				ELSE 当月棚卸出庫金額
			END
	
	       ,翌月ﾒﾆｭｰ廃棄数 =
	        CASE
	        	WHEN @TsukiKbn = 1 THEN 翌月ﾒﾆｭｰ廃棄数 + @mnyWK_Suryo
	            ELSE 翌月ﾒﾆｭｰ廃棄数
	        END
	       ,翌月ﾒﾆｭｰ廃棄金額 =
	        CASE
	        	WHEN @TsukiKbn = 1 THEN 翌月ﾒﾆｭｰ廃棄金額 + @numWK_Kingaku
	            ELSE 翌月ﾒﾆｭｰ廃棄金額
	        END
	       ,翌月棚卸出庫数 = 
	        CASE
	        	WHEN (@Haikibi <= @vcrTanaYMD_Last) AND ((@TsukiKbn = 1) OR (@vcrTanaYMD_TaisyoLast = '0000/00/00' AND @TsukiKbn = 0)) THEN 翌月棚卸出庫数 - (@mnyWK_Suryo)
				ELSE 翌月棚卸出庫数
			END
	       ,翌月棚卸出庫金額 = 
	        CASE
	        	WHEN (@Haikibi <= @vcrTanaYMD_Last) AND ((@TsukiKbn = 1) OR (@vcrTanaYMD_TaisyoLast = '0000/00/00' AND @TsukiKbn = 0)) THEN 翌月棚卸出庫金額 - (@numWK_Kingaku)
				ELSE 翌月棚卸出庫金額
			END
	       ,ﾕｰｻﾞID = @UserID
	       ,更新日付 = @Update
	        WHERE
			    企業CD = @KigyoCd
			    AND 店舗CD = @TenpoCd
			    AND 部門CD = @BumonCd
			    AND 企業食材CD = @vcrSyokuzaiCd
	END
		
	/* エラー時はロールバック */
	IF @@error <> 0 GOTO Error_RollBack  

    /* レコードデータの読込--食材廃棄-- */
    FETCH NEXT FROM csrSyokuzaiHaiki INTO
        @vcrSyokuzaiCd,@mnySyokuzaiSu,@mnyTanka,@mnyTanka_Hnb

END

/* カーソルを閉じる--食材廃棄-- */
Close csrSyokuzaiHaiki

/* カーソルを削除--食材廃棄-- */
DEALLOCATE csrSyokuzaiHaiki

/* 一時ファイル削除 */
DELETE FROM #食材廃棄

/* エラー時はロールバック */
IF @@error <> 0 GOTO Error_RollBack 


/* コミット */
COMMIT TRANSACTION      
RETURN 0

/* エラー時処理 */
Error_RollBack:
	/* ロールバック */
    ROLLBACK TRANSACTION    
    RETURN @intError

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

