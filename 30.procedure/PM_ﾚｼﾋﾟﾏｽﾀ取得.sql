SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 

DROP          PROCEDURE PM_ﾚｼﾋﾟﾏｽﾀ取得

GO



/*-----------------------------------------------------------------*/
/*   関数名　    : PM_レシピマスタ						                  */
/*   版数　　     : 004								        	        */
/*   機能概要   : レシピマスタ(GMF310)の表示				        	        */
/*   引数　　     : @intKigyoCD int		   (IN):企業コード		        	        */
/*		    @SysDate   varchar(10)      (IN):システム日付	             	        */
/*		    @intDaiBunruiCD int	   (IN):大分類コード 			        */
/* 	  	    @intTyuBunruiCD int         (IN):中分類コード			        */
/* 	  	    @intGyotaiCD int               (IN):業態コード			        */
/* 	  	    @intMenuCD int                (IN):メニューコード			        */
/*		    @HanseihinKBN                 (IN):半製品区分			        */
/*	              @intFLG int		   (IN):画面選択フラグ 			        */
/*   戻り値　     : 0；成功 1；失敗						        	        */
/*   備考									        	        */
/*   更新履歴   : 2001/03/27  Ver001	by 林田	        		        	        */
/*   　　　　       : 2001/05/16  Ver002	ﾃｰﾌﾞﾙﾚｲｱｳﾄ変更対応 by Shido.	        */
/*   　　　　       : 2001/05/18  Ver003	分類選択無し対応 by 山村	                  */
/*   　　　　       : 2001/05/22  Ver004	食材選択画面で半製品を出さない by 林田 */
/*   　　　　       : 2001/05/24  Ver005	レシピ登録画面で半製品の原価を表示する by 山村 */
/*   　　　　       : 2002/07/11  Rev 1.0.1	食材選択画面で同一食材の複数表示バグ修正 by 山村 */
/*----------------------------------------------------------------- */

CREATE          PROCEDURE PM_ﾚｼﾋﾟﾏｽﾀ取得
	@intKigyoCD int,				/* 企業コード */
	@SysDate varchar(10),			/* システム日付 */
 	@intDaiBunruiCD int,				/* 大分類コード */
 	@intTyuBunruiCD int,			/* 中分類コード */
	@intGyotaiCD int,				/* 業態コード */
	@intMenuCD varchar(13),				/* メニューコード */
	@HanseihinKBN int,				/* 半製品区分 */
	@intFLG int					/* 画面選択フラグ */

AS

SET NOCOUNT ON					/* コメントを表示させない */

/*------------------*/
/*       定義       	     */
/*------------------*/
DECLARE @intDaiBunruiCDF		numeric(4,0)	/* 大分類FROM */
DECLARE @intDaiBunruiCDT		numeric(4,0)	/* 大分類TO */
DECLARE @intTyuBunruiCDF		numeric(4,0)	/* 中分類FROM */
DECLARE @intTyuBunruiCDT		numeric(4,0)	/* 中分類TO */

DECLARE @varSysDate		varchar(10)		/* システム日付 */
SET @varSysDate=CONVERT(varchar,@SysDate)	

/*********************/
/*       処理      	       */
/*********************/

/* @intFLG
      1・・・ﾚｼﾋﾟ画面
      2・・・食材画面
      3・・・半製品の場合の初期画面
*/

IF  @intDaiBunruiCD = 0
	BEGIN
		SET @intDaiBunruiCDF=0
		SET @intDaiBunruiCDT=9999
	END
ELSE
	BEGIN
		SET @intDaiBunruiCDF=@intDaiBunruiCD
		SET @intDaiBunruiCDT=@intDaiBunruiCD
	END
IF  @intTyuBunruiCD = 0
	BEGIN
		SET @intTyuBunruiCDF=0
		SET @intTyuBunruiCDT=9999
	END
ELSE
	BEGIN
		SET @intTyuBunruiCDF=@intTyuBunruiCD
		SET @intTyuBunruiCDT=@intTyuBunruiCD
	END

	
IF  @intFLG=1  

	BEGIN

	SELECT
	 
		M_ﾚｼﾋﾟ.食材CD, 
		M_企業食材.企業食材名称, 
		WK_業者企業食材.規格, 
		M_ﾚｼﾋﾟ.使用数量, 
		M_単位.単位名称, 

		"単価" = 
			CASE WHEN M_企業食材.半製品区分=1 THEN
				CASE 
				WHEN (M_企業食材.調理倍率=0) OR (M_企業食材.調理倍率=NULL) THEN
	     				M_企業食材.半製品原価
				ELSE 	M_企業食材.半製品原価/M_企業食材.調理倍率
				END
			ELSE
				CASE 
				WHEN (M_企業食材.調理倍率=0) OR (M_企業食材.調理倍率=NULL) THEN
	     				WK_業者企業食材単価.単価
				ELSE WK_業者企業食材単価.単価/M_企業食材.調理倍率
				END
			END,	
	
		"金額" = 
			CASE WHEN M_企業食材.半製品区分=1 THEN
				CASE 
				WHEN (M_企業食材.調理倍率=0) OR (M_企業食材.調理倍率=NULL) THEN
	     				M_企業食材.半製品原価*M_ﾚｼﾋﾟ.使用数量
				ELSE 	M_企業食材.半製品原価/M_企業食材.調理倍率*M_ﾚｼﾋﾟ.使用数量
				END
			ELSE
				CASE 
				WHEN (M_企業食材.調理倍率=0) OR (M_企業食材.調理倍率=NULL) THEN
	     				WK_業者企業食材単価.単価*M_ﾚｼﾋﾟ.使用数量
				ELSE WK_業者企業食材単価.単価/M_企業食材.調理倍率*M_ﾚｼﾋﾟ.使用数量
				END
			END	
	
	FROM 
	
		((((M_ﾚｼﾋﾟ INNER JOIN M_企業食材 ON 
		(M_ﾚｼﾋﾟ.企業CD = M_企業食材.企業CD) AND 
		(M_ﾚｼﾋﾟ.食材CD = M_企業食材.企業食材CD)) 
	
	LEFT JOIN M_単位 ON 
		M_企業食材.調理単位CD = M_単位.単位CD) 
	
	LEFT JOIN 
		(SELECT 
			M_企業食材.企業CD, 
			M_企業食材.企業食材CD, 
			M_業者企業食材.業者CD AS 仕入先CD
	
		FROM M_企業食材 
		INNER JOIN M_業者企業食材
		ON M_業者企業食材.食材ID = 
			CASE 
				WHEN M_企業食材.新仕入先開始日<=@varSysDate THEN
	     				M_企業食材.新食材ID
				ELSE M_企業食材.旧食材ID
			END
		WHERE (M_企業食材.企業CD=@intKigyoCD) AND (M_企業食材.半製品区分=@HanseihinKBN))
	
	AS WK_企業食材 ON 
		(M_企業食材.企業食材CD = WK_企業食材.企業食材CD) AND 
		(M_企業食材.企業CD = WK_企業食材.企業CD)) 
	
	LEFT JOIN 
		(SELECT 
			M_業者企業食材.企業CD, 
			M_業者企業食材.業者CD, 
			M_業者企業食材.企業食材CD, 
			M_業者企業食材.規格
	
		FROM M_業者企業食材
		WHERE M_業者企業食材.企業CD=@intKigyoCD) 
	
	AS WK_業者企業食材 ON 
		(WK_企業食材.企業食材CD = WK_業者企業食材.企業食材CD) AND 
		(WK_企業食材.仕入先CD = WK_業者企業食材.業者CD) AND 
		(WK_企業食材.企業CD = WK_業者企業食材.企業CD)) 
	
	LEFT JOIN 
		(SELECT 
			M_業者企業食材.企業CD, 
			M_業者企業食材.業者CD, 
			M_業者企業食材.企業食材CD, 
	
			"単価" = 
				CASE 
				WHEN M_業者企業食材.新単価開始日<=@varSysDate THEN
					M_業者企業食材.本部新売価
				ELSE M_業者企業食材.本部旧売価
				END
	
		FROM M_業者企業食材
		WHERE M_業者企業食材.企業CD=@intKigyoCD) 
	
	AS WK_業者企業食材単価 ON 
		(WK_業者企業食材.企業食材CD = WK_業者企業食材単価.企業食材CD) AND 
		(WK_業者企業食材.業者CD = WK_業者企業食材単価.業者CD) AND 
		(WK_業者企業食材.企業CD = WK_業者企業食材単価.企業CD)
	
	WHERE (M_ﾚｼﾋﾟ.企業CD=@intKigyoCD) AND
	      (M_ﾚｼﾋﾟ.業態CD=@intGyotaiCD) AND
	      (M_ﾚｼﾋﾟ.ﾒﾆｭｰCD=@intMenuCD) AND 
	      (M_ﾚｼﾋﾟ.ﾒﾆｭｰ区分=@HanseihinKBN)

	GROUP BY 
		M_ﾚｼﾋﾟ.食材CD, 
		M_企業食材.企業食材名称, 
		WK_業者企業食材.規格, 
		M_ﾚｼﾋﾟ.使用数量, 
		M_単位.単位名称, 
		M_企業食材.調理倍率,
		WK_業者企業食材単価.単価,
		M_企業食材.半製品区分,
		M_企業食材.半製品原価

	END

ELSE IF  @intFLG=2  

	BEGIN

	SELECT	 
		
		WK_企業食材.企業食材CD, 
		WK_企業食材.企業食材名称, 
		WK_企業食材.規格,
		WK_企業食材.単位名称, 

		"単価" = 
			CASE WHEN WK_企業食材.半製品区分=1 THEN
				CASE 
				WHEN (WK_企業食材.調理倍率=0) OR (WK_企業食材.調理倍率=NULL) THEN
	     				WK_企業食材.半製品原価
				ELSE 	WK_企業食材.半製品原価/WK_企業食材.調理倍率
				END
			ELSE
				CASE 
				WHEN (WK_企業食材.調理倍率=0) OR (WK_企業食材.調理倍率=NULL) THEN
	     				WK_業者企業食材.単価
				ELSE WK_業者企業食材.単価/WK_企業食材.調理倍率
				END
			END	
	
	FROM 

		(SELECT 
			M_企業食材.企業食材CD, 
			M_企業食材.企業食材名称, 
			M_業者企業食材.規格,
			"食材ID" = 
				CASE 
					WHEN M_企業食材.新仕入先開始日<=@varSysDate THEN
		     				M_企業食材.新食材ID
					ELSE M_企業食材.旧食材ID
				END, 
			M_単位.単位名称, 
			M_企業食材.大分類CD, 
			M_企業食材.中分類CD, 
			M_企業食材.調理単位CD, 
			M_企業食材.半製品区分, 
			M_企業食材.調理倍率, 
			M_企業食材.半製品原価

		FROM (M_企業食材 
			LEFT JOIN M_単位 ON 
				M_企業食材.調理単位CD = M_単位.単位CD) 
			LEFT JOIN M_業者企業食材 ON 
				(CASE 
					WHEN M_企業食材.新仕入先開始日<=@varSysDate THEN
		     				M_企業食材.新食材ID
					ELSE M_企業食材.旧食材ID
				END = M_業者企業食材.食材ID)

		WHERE (M_企業食材.企業CD=@intKigyoCD) AND 
			(M_企業食材.大分類CD BETWEEN @intDaiBunruiCDF AND @intDaiBunruiCDT) AND 
			(M_企業食材.中分類CD BETWEEN @intTyuBunruiCDF AND @intTyuBunruiCDT) AND 
			((@HanseihinKBN = 1 AND Not(M_企業食材.半製品区分=1 And M_企業食材.企業食材CD=@intMenuCD) OR @HanseihinKBN = 0))

		GROUP BY 
			M_企業食材.企業食材CD, 
			M_企業食材.企業食材名称, 
			M_業者企業食材.規格, 
			M_企業食材.新仕入先開始日,
			M_企業食材.新食材ID,
			M_企業食材.旧食材ID, 
			M_単位.単位名称, 
			M_企業食材.大分類CD, 
			M_企業食材.中分類CD, 
			M_企業食材.調理単位CD, 
			M_企業食材.半製品区分, 
			M_企業食材.調理倍率, 
			M_企業食材.半製品原価, 
			M_企業食材.企業CD, 
			M_企業食材.半製品区分

		) AS WK_企業食材 

		LEFT JOIN 

		(SELECT 
			M_業者企業食材.食材ID, 
			"単価" = 
				CASE 
				WHEN M_業者企業食材.新単価開始日<=@varSysDate THEN
					M_業者企業食材.本部新売価
				ELSE M_業者企業食材.本部旧売価
				END
		FROM M_業者企業食材
		WHERE M_業者企業食材.企業CD=@intKigyoCD

		) AS WK_業者企業食材 ON

		WK_企業食材.食材ID = WK_業者企業食材.食材ID

	END

ELSE
	
	BEGIN

	SELECT 
		M_企業食材.企業食材CD,
		M_企業食材.企業食材名称, 
		M_企業食材.半製品原価, 
		Count(M_ﾚｼﾋﾟ.ﾒﾆｭｰCD)
	FROM M_企業食材 LEFT JOIN M_ﾚｼﾋﾟ

	ON (M_企業食材.企業食材CD = M_ﾚｼﾋﾟ.ﾒﾆｭｰCD) AND
	   (M_企業食材.企業CD = M_ﾚｼﾋﾟ.企業CD) AND 
	   (M_企業食材.半製品区分 = M_ﾚｼﾋﾟ.ﾒﾆｭｰ区分)

		WHERE M_企業食材.企業CD=@intKigyoCD AND 
			M_企業食材.半製品区分=@HanseihinKBN
			
	GROUP BY M_企業食材.企業食材CD, 
		 M_企業食材.企業食材名称, 
		 M_企業食材.半製品原価

	ORDER BY M_企業食材.企業食材CD

	END	

/*       戻り値正常化             */
RETURN 0







GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

