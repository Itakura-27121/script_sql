if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_ABCD分析]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_ABCD分析]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

CREATE  PROCEDURE PA_ABCD分析
	 @KigyoCd 			int					/* 企業CD */
	,@Jyoken 			int					/* 検索条件　年・月・日 */
	,@vcrTaisyobi_From  varchar(10) 		/* 対象日From */
	,@vcrTaisyobi_To  	varchar(10)   		/* 対象日To */
	,@TenpoCdData 		varchar(800)		/* 該当店舗CD (4)×件数分 */
	,@GokeiFlg 			int					/* 総合計を出力するか否かのﾌﾗｸﾞ */
	,@SessionID 		varchar(20)			/* ｾｯｼｮﾝID */
	,@SakuseiYMD 		varchar(19)			/* 作成日時 */
AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PA_ABCD分析
//  版数		: 001
//  機能概要	: ABCD分析用WKﾃｰﾌﾞﾙの作成
//  引数		: 
//  戻り値		:
//  備考		:
//  更新履歴　	: 2001/10/04 Rev 1.0.0 by 中本
//  　　　　	: 2001/10/31 Rev 1.0.1 ABCﾗﾝｸを開始値で判断する　by 中本
/⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*		定義		*/
/*------------------*/
/* 共通変数 */
DECLARE @intLoopCnt			int 			/* ﾙｰﾌﾟｶｳﾝﾀ */
DECLARE @vcrSysDate			varchar(19)		/* ｼｽﾃﾑ日付 */
DECLARE @intError			int				/* ｴﾗｰｺｰﾄﾞ */
DECLARE @numChkCd			numeric(8,0)	/* ﾏｽﾀ存在ﾁｪｯｸ用CD */
DECLARE @R_value			int				/* 戻り値 */
DECLARE @agstrQuery 		nvarchar(4000)	/* SQL文 */
DECLARE @agstrSELECT 		nvarchar(4000)	/* SELECT句 */
DECLARE @agstrFROM 			nvarchar(4000)	/* FROM句 */
DECLARE @agstrWHERE 		nvarchar(4000)	/* WHERE句 */
DECLARE @agstrGROUPBY 		nvarchar(4000)	/* GROUPBY句 */
DECLARE @vcrFileNm 			varchar(11)		/* ファイル名 */
DECLARE @intIdx 			int				/* ループカウンタ */
DECLARE @intStart 			int				/* 開始文字位置 */
DECLARE @numTenpoCd_SQL 	numeric(4,0)    /* 店舗CD */ 

DECLARE @numTenpoCd 		numeric(4,0)	/* 店舗CD */
DECLARE @vcrTenpoNm 		varchar(50)		/* 店舗名称 */
DECLARE @numMenuCd 			numeric(8,0)	/* ﾒﾆｭｰCD */
DECLARE @vcrMenuNm 			varchar(50)		/* ﾒﾆｭｰ名称 */
DECLARE @numSuryo 			numeric(7,0)	/* 数量 */
DECLARE @monKosei_S 		money			/* 数量構成比 */
DECLARE @numBaikaKingaku 	numeric(10,0)	/* 売価金額 */
DECLARE @numGenkaKingaku 	numeric(10,0)	/* 原価金額 */
DECLARE @numArari 			numeric(7,0)	/* 粗利 */
DECLARE @monKosei_A 		money			/* 粗利構成比 */

DECLARE @numTenpoCnt 		numeric(4,0)	/* 指定店舗件数 */

DECLARE @monRank_A 			money			/* ﾗﾝｸA */
DECLARE @monRank_B 			money			/* ﾗﾝｸB */
/* 数量ﾗﾝｸ、粗利ﾗﾝｸ登録時使用 */
DECLARE @numTenpoCd_R 		numeric(5,0)	/* 店舗CD */
DECLARE @numTenpoCd_R_WK    numeric(5,0)    /* 店舗CD */
DECLARE @numMenuBmnCd_R 	numeric(8,0)	/* ﾒﾆｭｰ部門CD */
DECLARE @numMenuCd_R 		numeric(8,0)	/* ﾒﾆｭｰCD */
DECLARE @monKosei_R 		money			/* 数量構成比 */
DECLARE @vcrMenuNm_R 		varchar(50)		/* ﾒﾆｭｰ名称 */
DECLARE @monRuikeihi 		money			/* 構成比の累計 */
DECLARE @vcrRank 			varchar(1)		/* ﾗﾝｸ */
DECLARE @intJuniCnt			int				/* 順位 */

/* ABCﾗﾝｸｾｯﾄ用一時テーブル作成 */
CREATE TABLE #ABC_Tbl(
	店舗CD 		numeric(5,0)
   ,順位 		numeric(3,0)
   ,曜日区分 	numeric(1,0)
   ,天候 		numeric(1,0)
   ,店舗名称 	varchar(50)
   ,ﾒﾆｭｰ部門CD 	numeric(8,0)
   ,ﾒﾆｭｰCD 		numeric(8,0)
   ,ﾒﾆｭｰ名称 	varchar(50)
   ,数量 		numeric(6,0)
   ,数量構成比 	money
   ,数量累計比 	money
   ,数量ﾗﾝｸ 	varchar(1)
   ,売上金額 	numeric(10,0)
   ,原価金額 	numeric(10,0)
   ,粗利 		numeric(7,0)
   ,粗利構成比 	money
   ,粗利累計比 	money
   ,粗利ﾗﾝｸ 	varchar(1)
   ,ABCDﾗﾝｸ 	varchar(1)
)

/*------------------------------------------------------------------------*/
/* 	    　　　			M_売上基本よりﾗﾝｸを取得 		                  */
/*------------------------------------------------------------------------*/
	SELECT 
		@monRank_A = ABCﾗﾝｸ_A
	   ,@monRank_B = ABCﾗﾝｸ_B
	FROM 
		M_売上基本 
	WHERE 
		企業CD = @KigyoCd

	IF @monRank_A = 0 AND @monRank_B = 0  /* 存在しない */
		RETURN 111

/*------------------------------------------------------------------------*/
/* 						 共通部分SQL文作成                                */
/*------------------------------------------------------------------------*/
IF @Jyoken = 3 
	SET @vcrFileNm = 'A_日別ﾒﾆｭｰF'
ELSE
	SET @vcrFileNm = 'A_月別ﾒﾆｭｰF'

/*------------------------------------------------------------------------*/
/* SELECT句 															  */
/*------------------------------------------------------------------------*/
SET @agstrSELECT = 'sum(' + @vcrFileNm + '.数量) as 数量,' + 
				   'sum(' + @vcrFileNm + '.売価金額) as 売価金額,sum(' + @vcrFileNm + '.原価金額) as 原価金額,' + 
				   '(sum(' + @vcrFileNm + '.売価金額)-sum(' + @vcrFileNm + '.原価金額)) as 粗利 '
IF @Jyoken = 3 and @vcrTaisyobi_From = @vcrTaisyobi_To 
	/* 日指定で1日のときは天候と曜日区分を取得 */
	SET @agstrSELECT = @agstrSELECT + ',A_日別売上F.曜日区分,A_日別売上F.天候 '
/*------------------------------------------------------------------------*/
/* FROM句 																  */
/*------------------------------------------------------------------------*/
IF @Jyoken = 3 and @vcrTaisyobi_From = @vcrTaisyobi_To 
	/* 日指定で1日のときは天候と曜日区分を取得 */
	SET @agstrFROM = 'from ' + @vcrFileNm + ',A_日別売上F'			 
ELSE
	SET @agstrFROM = 'from ' + @vcrFileNm 			 
/*------------------------------------------------------------------------*/
/* WHERE句 																  */
/*------------------------------------------------------------------------*/
IF @Jyoken = 3
	IF @vcrTaisyobi_From = @vcrTaisyobi_To
		SET @agstrWHERE = ' where ' + @vcrFileNm + '.企業CD = ' + CONVERT(varchar,@KigyoCd) +  
			   		      ' and ' +@vcrFileNm + '.売上日 = ' + '''' + @vcrTaisyobi_From +  '''' + 
			 		      'and A_日別売上F.企業CD = ' + @vcrFileNm + '.企業CD ' +
			 		      'and A_日別売上F.店舗CD = ' + @vcrFileNm + '.店舗CD ' +
			 		      'and A_日別売上F.売上日 = ' + '''' + @vcrTaisyobi_From + '''' 
	ELSE
		SET @agstrWHERE = ' where ' + @vcrFileNm + '.企業CD = ' + CONVERT(varchar,@KigyoCd) +  
		 				  ' and ' + @vcrFileNm + '.売上日 >= ' + '''' + @vcrTaisyobi_From  + '''' + 
						  ' and ' + @vcrFileNm + '.売上日 <= ' + '''' + @vcrTaisyobi_To  + ''''
ELSE
	SET @agstrWHERE = ' where ' + @vcrFileNm + '.企業CD = ' + CONVERT(varchar,@KigyoCd) + 
			          ' and ' + @vcrFileNm + '.売上年月 >= ' + '''' + @vcrTaisyobi_From  + '''' + 
					  ' and ' + @vcrFileNm + '.売上年月 <= ' + '''' + @vcrTaisyobi_To  + ''''

SET @agstrWHERE = @agstrWHERE + ' and ' + @vcrFileNm + '.数量 <> 0' 

IF @TenpoCdData <> 'NOSELECT'
BEGIN
	SET @intIdx = 0
	SET @intStart = 1
	SET @numTenpoCnt = CONVERT(numeric,LEN(@TenpoCdData)/4) 

	SET @numTenpoCd_SQL=SUBSTRING(@TenpoCdData,@intStart,4)			 /* 店舗CD取得 */
	SET @agstrWHERE = @agstrWHERE + ' and (' + @vcrFileNm + '.店舗CD =' + CONVERT(varchar,@numTenpoCd_SQL)
	SET @intIdx = @intIdx + 1
	SET @intStart =  @intStart + 4
	
	WHILE @intIdx < @numTenpoCnt
	BEGIN
		SET @numTenpoCd_SQL=SUBSTRING(@TenpoCdData,@intStart,4)		 /* 店舗CD取得 */
		SET @agstrWHERE = @agstrWHERE + ' or ' + @vcrFileNm + '.店舗CD =' + CONVERT(varchar,@numTenpoCd_SQL)
		SET	@intIdx = @intIdx + 1
		SET @intStart = @intStart + 4
	END
	SET @agstrWHERE = @agstrWHERE + ') '
END
/*------------------------------------------------------------------------*/
/* GROUP BY句 															  */
/*------------------------------------------------------------------------*/
IF @Jyoken = 3 and @vcrTaisyobi_From = @vcrTaisyobi_To 
	SET @agstrGROUPBY = ' GROUP BY A_日別売上F.曜日区分,A_日別売上F.天候,'
ELSE
	SET @agstrGROUPBY = ' GROUP BY '

SET @agstrGROUPBY = @agstrGROUPBY + 'M_店舗.店舗CD,M_店舗.店舗名称' 

/*------------------------------------------------------------------------*/
/* 	    　　　一時ﾃｰﾌﾞﾙへA_日別ﾒﾆｭｰFまたはA_月別ﾒﾆｭｰFの情報を登録 		  */
/*------------------------------------------------------------------------*/
SET @agstrQuery = 'INSERT INTO #ABC_Tbl(' +
				  '店舗CD,店舗名称,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰ名称' + 
    			  ',数量,数量構成比,売上金額' + 
                  ',原価金額,粗利,粗利構成比' 
IF @Jyoken = 3 and @vcrTaisyobi_From = @vcrTaisyobi_To 
	SET @agstrQuery = @agstrQuery + ',曜日区分,天候) ' 
ELSE
	SET @agstrQuery = @agstrQuery + ') ' 
 
SET @agstrQuery = @agstrQuery + 'SELECT A.店舗CD,A.店舗名称,A.ﾒﾆｭｰ部門CD,A.ﾒﾆｭｰCD' + 
				  ',CASE WHEN A.ﾒﾆｭｰ名称 IS NULL THEN ' + '''' + '　' + '''' + ' ELSE A.ﾒﾆｭｰ名称 END as ﾒﾆｭｰ名称' + 
				  ',A.数量,CASE WHEN B.数量 = 0 THEN 0 WHEN B.数量 <> 0 THEN A.数量/B.数量*100 END as 数量構成比 ' + 
				  ',A.売価金額,A.原価金額' + 
				  ',A.粗利,CASE WHEN B.粗利 = 0 THEN 0 WHEN B.粗利 <> 0 THEN A.粗利/B.粗利*100 END as 粗利構成比 '  

IF @Jyoken = 3 and @vcrTaisyobi_From = @vcrTaisyobi_To 
	SET @agstrQuery = @agstrQuery + ',A.曜日区分,A.天候 ' 
 
SET @agstrQuery = @agstrQuery + 'FROM ' + 
				  '(Select M_店舗.店舗CD,M_店舗.店舗名称,' + @agstrSELECT + ',' + @vcrFileNm + '.ﾒﾆｭｰ部門CD,' + @vcrFileNm + '.ﾒﾆｭｰCD,' + @vcrFileNm + '.ﾒﾆｭｰ名称 ' + 
				  @agstrFROM + ' ,M_店舗  ' + 
				  @agstrWHERE +
				  'and ' + @vcrFileNm + '.企業CD = M_店舗.企業CD and ' + @vcrFileNm + '.店舗CD = M_店舗.店舗CD ' + 
		          @agstrGROUPBY + ',' + @vcrFileNm + '.ﾒﾆｭｰ部門CD,' + @vcrFileNm + '.ﾒﾆｭｰCD,' + @vcrFileNm + '.ﾒﾆｭｰ名称) as A,' + 
				  '(Select M_店舗.店舗CD,M_店舗.店舗名称,' + @agstrSELECT + 
				  @agstrFROM + ' ,M_店舗  ' + 
				  @agstrWHERE + 
				  'and ' + @vcrFileNm + '.企業CD = M_店舗.企業CD and ' + @vcrFileNm + '.店舗CD = M_店舗.店舗CD ' + 
				  @agstrGROUPBY + ') as B WHERE A.店舗CD=B.店舗CD ' 
  
SET @intError = 0
EXEC(@agstrQuery) 
SET @intError = @@error 
IF @intError <> 0 RETURN 222

/*------------------------------------------------------------------------*/
/* 	    　　　		 店舗指定なしのときは総合計も登録   				  */
/*------------------------------------------------------------------------*/
IF @GokeiFlg = 1 
BEGIN
	SET @agstrQuery = 'INSERT INTO #ABC_Tbl(' +
					  '店舗CD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰ名称' + 
	    			  ',数量,数量構成比,売上金額' + 
	                  ',原価金額,粗利,粗利構成比,曜日区分)' +
					  'SELECT 99999,A.ﾒﾆｭｰ部門CD,A.ﾒﾆｭｰCD,A.ﾒﾆｭｰ名称' + 
					  ',A.数量,CASE WHEN B.数量 = 0 THEN 0 WHEN B.数量 <> 0 THEN A.数量/B.数量*100 END as 数量構成比' + 
					  ',A.売上金額,A.原価金額' + 
					  ',A.粗利,CASE WHEN B.粗利 = 0 THEN 0 WHEN B.粗利 <> 0 THEN A.粗利/B.粗利*100 END as 粗利構成比' + 
					  ',A.曜日区分 ' + 
					  'FROM ' + 
					  '(Select ' +  
					  'sum(数量) as 数量' + 
				      ',sum(売上金額) as 売上金額,sum(原価金額) as 原価金額' + 
				      ',(sum(売上金額)-sum(原価金額)) as 粗利 ' + 
					  ',ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰ名称,max(曜日区分) as 曜日区分 FROM #ABC_Tbl ' + 
					  'GROUP BY ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰ名称) as A,' + 
					  '(Select ' +    
					  'sum(数量) as 数量' + 
				      ',sum(売上金額) as 売上金額,sum(原価金額) as 原価金額' + 
				      ',(sum(売上金額)-sum(原価金額)) as 粗利 ' + 
					  'FROM #ABC_Tbl) as B' 

	SET @intError = 0
	EXEC(@agstrQuery) 
	SET @intError = @@error 
	IF @intError <> 0 RETURN 222

END

/*------------------------------------------------------------------------*/
/* 	    　　　			数量ﾗﾝｸを求め一時ﾃｰﾌﾞﾙへ登録	  				  */
/*------------------------------------------------------------------------*/
DECLARE csrSuryoRank CURSOR FOR
SELECT 
	店舗CD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰ名称,数量構成比 
FROM 
	#ABC_Tbl
ORDER BY 
	店舗CD,数量 DESC,粗利 DESC

/* カーソルを開く */
OPEN csrSuryoRank

/* レコードデータの読込 */
FETCH NEXT FROM csrSuryoRank INTO
	@numTenpoCd_R,@numMenuBmnCd_R,@numMenuCd_R,@vcrMenuNm_R,@monKosei_R

/* 件数分繰り返す */
SET @numTenpoCd_R_WK = 0
WHILE @@FETCH_STATUS <> -1
BEGIN
	IF @numTenpoCd_R_WK <> @numTenpoCd_R 
	BEGIN
		SET @numTenpoCd_R_WK = @numTenpoCd_R 
		SET @monRuikeihi = 0
	END
	/* ﾗﾝｸを求める */
	IF @monRuikeihi+0.1 > @monRank_B 
		SET @vcrRank = 'C'
	ELSE
		IF @monRuikeihi+0.1 > @monRank_A 
			SET @vcrRank = 'B'
		ELSE
			SET @vcrRank = 'A'
	/* 累計比を求める */
	SET @monRuikeihi = @monRuikeihi + @monKosei_R	
	/* 更新 */
	SET @intError = 0
	UPDATE 
		#ABC_Tbl
	SET
		数量累計比 = @monRuikeihi
		,数量ﾗﾝｸ = @vcrRank
	WHERE
		店舗CD = @numTenpoCd_R
		AND ﾒﾆｭｰ部門CD = @numMenuBmnCd_R
		AND ﾒﾆｭｰCD = @numMenuCd_R
		AND ﾒﾆｭｰ名称 = @vcrMenuNm_R
	SET @intError = @@error 
	IF @intError <> 0 RETURN 222

	/* レコードデータの読込 */
	FETCH NEXT FROM csrSuryoRank INTO
		@numTenpoCd_R,@numMenuBmnCd_R,@numMenuCd_R,@vcrMenuNm_R,@monKosei_R
END

/* カーソルを閉じる */
Close csrSuryoRank
/* カーソルを削除 */
DEALLOCATE csrSuryoRank

/*------------------------------------------------------------------------*/
/* 	    　　　		　粗利ﾗﾝｸを求め一時ﾃｰﾌﾞﾙへ登録 		  				  */
/*------------------------------------------------------------------------*/
DECLARE csrArariRank CURSOR FOR
SELECT 
	店舗CD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰ名称,粗利構成比 
FROM 
	#ABC_Tbl
ORDER BY 
	店舗CD,粗利 DESC,数量 DESC

/* カーソルを開く */
OPEN csrArariRank

/* レコードデータの読込 */
FETCH NEXT FROM csrArariRank INTO
	@numTenpoCd_R,@numMenuBmnCd_R,@numMenuCd_R,@vcrMenuNm_R,@monKosei_R

/* 件数分繰り返す */
SET @numTenpoCd_R_WK = 0
WHILE @@FETCH_STATUS <> -1
BEGIN
	IF @numTenpoCd_R_WK <> @numTenpoCd_R 
	BEGIN
		SET @numTenpoCd_R_WK = @numTenpoCd_R 
		SET @monRuikeihi = 0
	END
	/* ﾗﾝｸを求める */
	IF @monRuikeihi+0.1 > @monRank_B 
		SET @vcrRank = 'C'
	ELSE
		IF @monRuikeihi+0.1 > @monRank_A 
			SET @vcrRank = 'B'
		ELSE
			SET @vcrRank = 'A'
	/* 累計比を求める */
	SET @monRuikeihi = @monRuikeihi + @monKosei_R	
	/* 更新 */
	SET @intError = 0
	UPDATE 
		#ABC_Tbl
	SET
		粗利累計比 = @monRuikeihi
		,粗利ﾗﾝｸ = @vcrRank
	WHERE
		店舗CD = @numTenpoCd_R
		AND ﾒﾆｭｰ部門CD = @numMenuBmnCd_R
		AND ﾒﾆｭｰCD = @numMenuCd_R
		AND ﾒﾆｭｰ名称 = @vcrMenuNm_R
	SET @intError = @@error 
	IF @intError <> 0 RETURN 222

	/* レコードデータの読込 */
	FETCH NEXT FROM csrArariRank INTO
		@numTenpoCd_R,@numMenuBmnCd_R,@numMenuCd_R,@vcrMenuNm_R,@monKosei_R
END

/* カーソルを閉じる */
Close csrArariRank
/* カーソルを削除 */
DEALLOCATE csrArariRank

/*------------------------------------------------------------------------*/
/* 	    　　　		　一時ﾃｰﾌﾞﾙのABCDﾗﾝｸを登録 		  				  	  */
/*------------------------------------------------------------------------*/
	SET @intError = 0
	UPDATE 
		#ABC_Tbl
	SET
		ABCDﾗﾝｸ = 'A'
	WHERE
		数量ﾗﾝｸ = 'A'
		AND 粗利ﾗﾝｸ = 'A'
	SET @intError = @@error 
	IF @intError <> 0 RETURN 222

	SET @intError = 0
	UPDATE 
		#ABC_Tbl
	SET
		ABCDﾗﾝｸ = 'B'
	WHERE
		数量ﾗﾝｸ = 'C'
		AND 粗利ﾗﾝｸ = 'A'
	SET @intError = @@error 
	IF @intError <> 0 RETURN 222

	SET @intError = 0
	UPDATE 
		#ABC_Tbl
	SET
		ABCDﾗﾝｸ = 'C'
	WHERE
		数量ﾗﾝｸ = 'A'
		AND 粗利ﾗﾝｸ = 'C'
	SET @intError = @@error 
	IF @intError <> 0 RETURN 222

	SET @intError = 0
	UPDATE 
		#ABC_Tbl
	SET
		ABCDﾗﾝｸ = 'D'
	WHERE
		数量ﾗﾝｸ = 'C'
		AND 粗利ﾗﾝｸ = 'C'
	SET @intError = @@error 
	IF @intError <> 0 RETURN 222

/*------------------------------------------------------------------------*/
/* 	    　　　		　一時ﾃｰﾌﾞﾙに順位を登録 		  				  	  */
/*------------------------------------------------------------------------*/
DECLARE csrJuni CURSOR FOR
SELECT 
	店舗CD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰ名称
FROM 
	#ABC_Tbl
WHERE 
	ABCDﾗﾝｸ IN ('A','B','C','D')
ORDER BY 
	店舗CD,ABCDﾗﾝｸ ASC,粗利 DESC,数量 DESC

/* カーソルを開く */
OPEN csrJuni

/* レコードデータの読込 */
FETCH NEXT FROM csrJuni INTO
	@numTenpoCd_R,@numMenuBmnCd_R,@numMenuCd_R,@vcrMenuNm_R

/* 件数分繰り返す */
SET @numTenpoCd_R_WK = 0
SET @intJuniCnt = 0
WHILE @@FETCH_STATUS <> -1
BEGIN
	/* 累計比を求める */
	IF (@numTenpoCd_R_WK <> @numTenpoCd_R) 
	BEGIN
		SET @numTenpoCd_R_WK = @numTenpoCd_R 
		SET @intJuniCnt = 0
	END

	SET @intJuniCnt = @intJuniCnt + 1

	/* 更新 */
	SET @intError = 0
	UPDATE 
		#ABC_Tbl
	SET
		順位 = @intJuniCnt
	WHERE
		店舗CD = @numTenpoCd_R
		AND ﾒﾆｭｰ部門CD = @numMenuBmnCd_R
		AND ﾒﾆｭｰCD = @numMenuCd_R
		AND ﾒﾆｭｰ名称 = @vcrMenuNm_R
	SET @intError = @@error 
	IF @intError <> 0 RETURN 222

	/* レコードデータの読込 */
	FETCH NEXT FROM csrJuni INTO
		@numTenpoCd_R,@numMenuBmnCd_R,@numMenuCd_R,@vcrMenuNm_R
END

/* カーソルを閉じる */
Close csrJuni
/* カーソルを削除 */
DEALLOCATE csrJuni

/*------------------------------------------------------------------------*/
/*                	  一時ﾃｰﾌﾞﾙからWKﾃｰﾌﾞﾙへ出力                	      */
/*------------------------------------------------------------------------*/
SET @intError = 0

/* トランザクション */
/* BEGIN TRANSACTION */	

INSERT INTO WA_ABCD分析(
	SESSIONID,作成日時
   ,企業CD,店舗CD,順位
   ,曜日区分,天候,店舗名称
   ,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰ名称
   ,数量
   ,売上金額,原価金額
   ,粗利
   ,ABCDﾗﾝｸ
)
SELECT 
	@SessionID,@SakuseiYMD
   ,@KigyoCd,店舗CD,順位
   ,曜日区分,天候,店舗名称
   ,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰ名称
   ,数量
   ,売上金額,原価金額
   ,粗利
   ,ABCDﾗﾝｸ
FROM #ABC_Tbl
SET @intError = @@error 
IF @intError <> 0 GOTO ERROR_ROLLBACK

/*------------------------------------------------------------------------*/
/* 		正常終了時の処理												  */
/*------------------------------------------------------------------------*/
/* コミット */
/* COMMIT TRANSACTION */		
RETURN @intError 

/*------------------------------------------------------------------------*/
/* 		エラー時の処理													  */
/*------------------------------------------------------------------------*/
ERROR_ROLLBACK:
/* ロールバック */
/* ROLLBACK TRANSACTION */	
RETURN @intError


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

