if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_店舗別日次予実表]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_店舗別日次予実表]
GO


SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE        PROCEDURE PA_店舗別日次予実表
	 @KigyoCd 				int		/* 企業CD */
	,@vcrTaisyobi_From  		varchar(10) 		/* 対象日From */
	,@vcrTaisyobi_To  		varchar(10)   		/* 対象日To */
	,@vcrTaisyobiZen_From  	varchar(10) 		/* 前年対象日From */
	,@vcrTaisyobiZen_To  	varchar(10)   		/* 前年対象日To */
	,@vcrSyuCd  			varchar(2)   		/* 対象期間開始日の週CD */
	,@vcrSyuSyonichi_Next	varchar(10)   		/* 対象期間の翌年の週初日（暦上）  */
	,@numSyuYobi 		int			/* 対象企業の初曜日（週始め） */
	,@TenpoCdData 		varchar(800)		/* 該当店舗CD (4)×件数分 */
	,@SessionID 			varchar(20)		/* ｾｯｼｮﾝID */
	,@SakuseiYMD 		varchar(19)		/* 作成日時 */
AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PA_店舗別日次予実表
//  版数		: 001
//  機能概要		: 店舗別日次予実表用WKﾃｰﾌﾞﾙの作成
//  引数		: 
//  戻り値		:
//  備考		:
//  更新履歴 		: 2002/03/20 Rev1.0.0 by 宮城
//  更新履歴 		: 2002/06/12 Rev1.1.0 by 宮城
//  更新履歴 		: 2002/10/11 Rev1.2.0 by 宮城
//  更新履歴 		: 2003/07/28 Rev3.7.28 by 藤田　勤怠予定出力区分により情報元の制御
//  更新履歴 		: 2003/09/03 Rev3.9.3 by 山村　仕入実績の返品データはマイナス処理するように修正
/⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*		定義		*/
/*------------------*/
/* 共通変数 */
DECLARE @intError			int				/* ｴﾗｰｺｰﾄﾞ */
DECLARE @R_value			int				/* 戻り値 */
DECLARE @agstrQuery 		nvarchar(4000)	/* SQL文 */
DECLARE @agstrSELECT 		nvarchar(4000)	/* SELECT句 */
DECLARE @agstrWHERE 		nvarchar(4000)	/* WHERE句 */
DECLARE @agstrWHERE_YOSAN 	nvarchar(4000)	/* WHERE句 */
DECLARE @agstrWHERE_ZEN 	nvarchar(4000)	/* WHERE句 */
DECLARE @agstrWHERE_Jinin 	nvarchar(4000)	/* WHERE句 */
DECLARE @agstrWHERE_Shiire 	nvarchar(4000)	/* WHERE句 */
DECLARE @agstrWHERE_Jitudou 	nvarchar(4000)	/* WHERE句 */
DECLARE @intIdx 			int				/* ループカウンタ */
DECLARE @intIdx2 			int				/* ループカウンタ */
DECLARE @intStart 			int				/* 開始文字位置 */
DECLARE @numTenpoCd_SQL 	numeric(4,0)    /* 店舗CD */ 
DECLARE @intKintaiYotei		int 		/* 勤怠予定出力区分 */

DECLARE @numTenpoCd 		numeric(4,0)	/* 店舗CD */
DECLARE @vcrTenpoNm 		varchar(50)		/* 店舗名称 */
DECLARE @vcrSyuCd_WK 		varchar(2)		/* 週CD */
DECLARE @numY_Kingaku 		numeric(10,0)	/* 予算金額 */
DECLARE @numJ_Kyakusu 		numeric(7,0)	/* 実績客数 */
DECLARE @numJ_Kingaku 		numeric(10,0)	/* 実績金額 */
DECLARE @numZJ_Kingaku 		numeric(10,0)	/* 前年実績金額 */

DECLARE @numSyainTime 		numeric(10,3)	/* 社員労働時間 */
DECLARE @numPATime 		numeric(10,3)	/* PA労働時間 */
DECLARE @numNikkei 		numeric(10,3)	/* 日計 */


DECLARE @numShiireKingaku 	numeric(12,0)	/* 仕入金額 */

DECLARE @numTenpoCnt 		numeric(4,0)	/* 指定店舗件数 */
DECLARE @vcrUriDate  		varchar(10) 	/* 売上日 */
DECLARE @vcrUriDate_Zen  	varchar(10) 	/* 前年売上日 */
DECLARE @vcrShiireDate  		varchar(10) 	/* 精算仕入日 */
DECLARE @numYobiKbn 		int		/* 曜日区分 */
DECLARE @numTenkiKbn 		int		/* 天候区分 */

/* WKﾃｰﾌﾞﾙ登録時使用 */
DECLARE @numTenpoCd_WK 		numeric(4,0)	/* 店舗CD */
DECLARE @vcrTenpoNm_WK 		varchar(50)		/* 店舗名称 */
DECLARE @numDayCnt 			int				/* 対象期間が何日あるか */
DECLARE @numSyuCnt 			int	
DECLARE @numSyuCntIdx 			int	

CREATE TABLE #YOJITSU_Tbl(
	店舗CD			numeric(5,0)
   ,店舗名称  		varchar(50)
   ,売上日		varchar(10)
   ,天候		int
   ,予算金額		numeric(10,0)
   ,実績客数		numeric(10,0)
   ,実績金額		numeric(10,0)
)

CREATE TABLE #JITSU_ZEN_Tbl(
	店舗CD			numeric(5,0)
   ,店舗名称  		varchar(50)
   ,週CD			varchar(6)
   ,曜日区分  		int
   ,前年売上日		varchar(10)
   ,前年実績金額	numeric(10,0)
)
CREATE TABLE #Jinin_Tbl(
    店舗CD			numeric(5,0)
   ,年月日		varchar(10)
   ,社員労働時間	money
   ,PA労働時間	money
   ,日計   		money
)
CREATE TABLE #Shiire_Tbl(
    店舗CD			numeric(5,0)
   ,精算仕入日		varchar(10)
   ,店舗伝票合計金額 	numeric(10,0)
)
CREATE TABLE #Jitudou_Tbl(
    店舗CD			numeric(5,0)
   ,年月日		varchar(10)
   ,社員労働時間	money
   ,PA労働時間	money
   ,日計   		money
)
	/* M_企業修正存在ﾁｪｯｸ */
	SELECT 
		@intKintaiYotei = 勤怠予定出力区分 
	FROM 
		M_企業修正 
	WHERE 
		企業CD = @KigyoCd

/*------------------------------------------------------------------------*/
/* WHERE句作成															  */
/*------------------------------------------------------------------------*/
SET @agstrWHERE = ' WHERE (A_日別売上F.企業CD=' + CONVERT(varchar,@KigyoCd) + ')' +    
   		  	      ' AND (A_日別売上F.売上日>=' + '''' + @vcrTaisyobi_From  + '''' + 
				  ' AND A_日別売上F.売上日<=' + '''' + @vcrTaisyobi_To  + '''' + ')' 
SET @agstrWHERE_ZEN = ' WHERE (A_日別売上F.企業CD=' + CONVERT(varchar,@KigyoCd) + ')' +    
   		  	      	  ' AND (A_日別売上F.売上日>=' + '''' + @vcrTaisyobiZen_From  + '''' + 
				  	  ' AND A_日別売上F.売上日<=' + '''' + @vcrTaisyobiZen_To  + '''' + ')' 
SET @agstrWHERE_YOSAN = ' WHERE (A_日別売上予算F.企業CD=' + CONVERT(varchar,@KigyoCd) + ')' +    
 				  	    ' AND (A_日別売上予算F.売上日>=' + '''' + @vcrTaisyobi_From  + '''' + 
				        ' AND A_日別売上予算F.売上日<=' + '''' + @vcrTaisyobi_To  + '''' + ')' 

/* 勤怠予定出力区分により作成															  */
IF @intKintaiYotei = 1
	BEGIN
	SET @agstrWHERE_Jinin = ' WHERE (E_人員配置F.企業CD=' + CONVERT(varchar,@KigyoCd) + ')' +    
	 				' AND (E_人員配置F.年月日>=' + '''' + @vcrTaisyobi_From  + '''' + 
					' AND E_人員配置F.年月日<=' + '''' + @vcrTaisyobi_To  + '''' + ')' 
	END
ELSE
	BEGIN
	SET @agstrWHERE_Jinin = ' WHERE (B_勤怠予定ﾃﾞｰﾀ.企業CD=' + CONVERT(varchar,@KigyoCd) + ')' +                       
	 				' AND (B_勤怠予定ﾃﾞｰﾀ.年月日>=' + '''' + @vcrTaisyobi_From  + '''' +               
					' AND B_勤怠予定ﾃﾞｰﾀ.年月日<=' + '''' + @vcrTaisyobi_To  + '''' + ')'              
	END

SET @agstrWHERE_Shiire =  ' WHERE (S_仕入伝票HF.企業CD=' + CONVERT(varchar,@KigyoCd) + ')' +    
 				  	  ' AND (S_仕入伝票HF.精算仕入日>=' + '''' + @vcrTaisyobi_From  + '''' + 
				        ' AND S_仕入伝票HF.精算仕入日<=' + '''' + @vcrTaisyobi_To  + '''' + ')' 

SET @agstrWHERE_Jitudou = ' WHERE (B_日別実働時間F.企業CD=' + CONVERT(varchar,@KigyoCd) + ')' +    
 				  	    ' AND (B_日別実働時間F.年月日>=' + '''' + @vcrTaisyobi_From  + '''' + 
				        ' AND B_日別実働時間F.年月日<=' + '''' + @vcrTaisyobi_To  + '''' + ')' 

IF @TenpoCdData <> 'NOSELECT'
BEGIN
	SET @intIdx = 0
	SET @intStart = 1
	SET @numTenpoCnt = CONVERT(numeric,LEN(@TenpoCdData)/4) 
	SET @numTenpoCd_SQL=SUBSTRING(@TenpoCdData,@intStart,4)			 /* 店舗CD取得 */

	SET @agstrWHERE = @agstrWHERE + ' AND (A_日別売上F.店舗CD =' + CONVERT(varchar,@numTenpoCd_SQL)
	SET @agstrWHERE_ZEN = @agstrWHERE_ZEN + ' AND (A_日別売上F.店舗CD =' + CONVERT(varchar,@numTenpoCd_SQL)
	SET @agstrWHERE_YOSAN = @agstrWHERE_YOSAN + ' AND (A_日別売上予算F.店舗CD =' + CONVERT(varchar,@numTenpoCd_SQL)
	IF @intKintaiYotei = 1
		BEGIN
        	SET @agstrWHERE_Jinin = @agstrWHERE_Jinin + ' AND (E_人員配置F.店舗CD =' + CONVERT(varchar,@numTenpoCd_SQL)
		END
	ELSE
		BEGIN
        	SET @agstrWHERE_Jinin = @agstrWHERE_Jinin + ' AND (B_勤怠予定ﾃﾞｰﾀ.店舗CD =' + CONVERT(varchar,@numTenpoCd_SQL)
		END
	SET @agstrWHERE_Shiire = @agstrWHERE_Shiire + ' AND (S_仕入伝票HF.店舗CD =' + CONVERT(varchar,@numTenpoCd_SQL)
        SET @agstrWHERE_Jitudou = @agstrWHERE_Jitudou + ' AND (B_日別実働時間F.店舗CD =' + CONVERT(varchar,@numTenpoCd_SQL)

	SET @intIdx = @intIdx + 1
	SET @intStart =  @intStart + 4
	
	WHILE @intIdx < @numTenpoCnt
	BEGIN
		SET @numTenpoCd_SQL=SUBSTRING(@TenpoCdData,@intStart,4)		 /* 店舗CD取得 */

		SET @agstrWHERE = @agstrWHERE + ' or A_日別売上F.店舗CD =' + CONVERT(varchar,@numTenpoCd_SQL)
		SET @agstrWHERE_ZEN = @agstrWHERE_ZEN + ' or A_日別売上F.店舗CD =' + CONVERT(varchar,@numTenpoCd_SQL)
		SET @agstrWHERE_YOSAN = @agstrWHERE_YOSAN + ' or A_日別売上予算F.店舗CD =' + CONVERT(varchar,@numTenpoCd_SQL)
		IF @intKintaiYotei = 1
			BEGIN
			SET @agstrWHERE_Jinin = @agstrWHERE_Jinin + ' or E_人員配置F.店舗CD =' + CONVERT(varchar,@numTenpoCd_SQL)
			END
		ELSE
			BEGIN
			SET @agstrWHERE_Jinin = @agstrWHERE_Jinin + ' or B_勤怠予定ﾃﾞｰﾀ.店舗CD =' + CONVERT(varchar,@numTenpoCd_SQL)
			END
		SET @agstrWHERE_Shiire = @agstrWHERE_Shiire + ' or S_仕入伝票HF.店舗CD =' + CONVERT(varchar,@numTenpoCd_SQL)
		SET @agstrWHERE_Jitudou = @agstrWHERE_Jitudou + ' or B_日別実働時間F.店舗CD =' + CONVERT(varchar,@numTenpoCd_SQL)

		SET	@intIdx = @intIdx + 1
		SET @intStart = @intStart + 4
	END
	SET @agstrWHERE = @agstrWHERE + ') '
	SET @agstrWHERE_ZEN = @agstrWHERE_ZEN + ') '
	SET @agstrWHERE_YOSAN = @agstrWHERE_YOSAN + ') '
	SET @agstrWHERE_Jinin = @agstrWHERE_Jinin + ') '
	SET @agstrWHERE_Shiire = @agstrWHERE_Shiire + ') '
	SET @agstrWHERE_Jitudou = @agstrWHERE_Jitudou + ') '
END

/*------------------------------------------------------------------------*/
/* 	     一時ﾃｰﾌﾞﾙへA_日別売上F、A_日別売上予算Fの情報を登録 	 		  */
/*------------------------------------------------------------------------*/
SET @agstrQuery = 'INSERT INTO #YOJITSU_Tbl(' +
				  '店舗CD,店舗名称,売上日,天候,予算金額,実績客数,実績金額' + 
				  ') ' + 
				  'SELECT a.店舗CD,M_店舗.店舗名称,a.売上日,' +
			   	  'CASE WHEN A_日別売上F.天候 IS NULL THEN 0 ELSE A_日別売上F.天候 END AS 天候 ' + 
				  ',sum(a.予算金額) as 予算金額' + 
				  ',sum(a.実績客数) as 実績客数,sum(a.実績金額) as 実績金額 ' + 
				  'FROM (' + 
				  'SELECT A_日別売上F.企業CD,A_日別売上F.店舗CD as 店舗CD' + 
				  ',A_日別売上F.売上日 ' + 
				  ',0 as 予算金額' + 
				  ',A_日別売上F.客数 as 実績客数 ' + 
				  ',A_日別売上F.純売上 as 実績金額 ' + 
				  'FROM A_日別売上F ' +
  				  'inner join M_店舗 on ' +
				  'A_日別売上F.企業CD = M_店舗.企業CD  ' +
				  'AND A_日別売上F.店舗CD = M_店舗.店舗CD ' +
				  @agstrWHERE + 
				  'union ' + 
				  'SELECT A_日別売上予算F.企業CD,A_日別売上予算F.店舗CD' + 
				  ',A_日別売上予算F.売上日 ' + 
				  ',A_日別売上予算F.金額 as 予算金額' + 
				  ',0 as 実績客数,0 as 実績金額 ' + 
				  'FROM A_日別売上予算F ' + 
  				  'inner join M_店舗 on ' +
				  'A_日別売上予算F.企業CD = M_店舗.企業CD  ' +
				  'AND A_日別売上予算F.店舗CD = M_店舗.店舗CD ' +
				  @agstrWHERE_YOSAN + 
				  ') as a ' + 
				  'left join (select A_日別売上F.* from A_日別売上F ' +
				  'inner join M_店舗 on ' +
				  'A_日別売上F.企業CD = M_店舗.企業CD  ' +
				  'AND A_日別売上F.店舗CD = M_店舗.店舗CD ' +
				  'where A_日別売上F.企業CD = ' + CONVERT(varchar,@KigyoCd) + 
			            ') as A_日別売上F on ' + 
				  'a.企業CD = A_日別売上F.企業CD  ' +
				  'and a.店舗CD = A_日別売上F.店舗CD ' + 
				  'and a.売上日 = A_日別売上F.売上日 ' +
				  ',M_店舗 ' + 
				  'WHERE M_店舗.企業CD = a.企業CD and M_店舗.店舗CD = a.店舗CD ' + 
				  'group by a.店舗CD,M_店舗.店舗名称,a.売上日,A_日別売上F.天候 '

SET @intError = 0
EXEC(@agstrQuery) 
SET @intError = @@error 
IF @intError <> 0 RETURN 110

/*------------------------------------------------------------------------*/
/* 	     一時ﾃｰﾌﾞﾙへA_日別売上Fの前年情報を登録 				 		  */
/*------------------------------------------------------------------------*/
SET @agstrQuery = 'INSERT INTO #JITSU_ZEN_Tbl(' +
				  '店舗CD,店舗名称,週CD,曜日区分,前年売上日,前年実績金額' + 
				  ') ' + 
				  'SELECT A_日別売上F.店舗CD,M_店舗.店舗名称' + 
				  ',RIGHT(A_日別売上F.週CD,2),A_日別売上F.曜日区分,A_日別売上F.売上日' + 
				  ',A_日別売上F.純売上 ' + 
				  'FROM A_日別売上F ' +
  				  'inner join M_店舗 on ' +
				  'A_日別売上F.企業CD = M_店舗.企業CD  ' +
				  'AND A_日別売上F.店舗CD = M_店舗.店舗CD ' +
				 @agstrWHERE_ZEN  

SET @intError = 0
EXEC(@agstrQuery) 
SET @intError = @@error 
IF @intError <> 0 RETURN 111
/*------------------------------------------------------------------------*/
/* 	     一時ﾃｰﾌﾞﾙへE_人員配置Fの情報を登録 				 		  */
/*------------------------------------------------------------------------*/
/* 勤怠予定出力区分により作成															  */
IF @intKintaiYotei = 1
	BEGIN
	SET @agstrQuery = 'INSERT INTO #Jinin_Tbl(' +
					  '店舗CD,年月日,社員労働時間,PA労働時間,日計' + 
					  ') ' + 
					  ' SELECT a.店舗CD,a.年月日' + 
					  ' ,sum(a.社員労働時間) as 社員労働時間' + 
					  ' ,sum(a.PA労働時間) as PA労働時間,sum(a.社員労働時間 + a.PA労働時間) as 日計 ' + 
					  ' FROM (' + 
					  ' SELECT E_人員配置F.店舗CD,E_人員配置F.年月日' + 
					  ' ,sum(E_人員配置F.労働時間) as 社員労働時間,0 as PA労働時間' + 
					  ' FROM E_人員配置F ' + 
					  ' inner join M_店舗 on ' +   
					  ' E_人員配置F.企業CD = M_店舗.企業CD ' +
					  ' and E_人員配置F.店舗CD = M_店舗.店舗CD ' +
					  ' inner join M_社員 on ' +
					  ' E_人員配置F.企業CD = M_社員.企業CD ' +
					  ' and E_人員配置F.店舗CD = M_社員.店舗CD ' +
					  ' and E_人員配置F.社員CD = M_社員.社員CD ' +
					 @agstrWHERE_Jinin + 
					  ' and M_社員.社員区分 = 0 ' + 
					  ' group by E_人員配置F.店舗CD,E_人員配置F.年月日 ' + 
					  ' union ' +
		 			  ' SELECT E_人員配置F.店舗CD,E_人員配置F.年月日' + 
					  ' ,0 as 社員労働時間,sum(E_人員配置F.労働時間) as PA労働時間' + 
					  ' FROM E_人員配置F ' + 
					  ' inner join M_店舗 on ' +   
					  ' E_人員配置F.企業CD = M_店舗.企業CD ' +
					  ' and E_人員配置F.店舗CD = M_店舗.店舗CD ' +
					  ' inner join M_社員 on ' +
					  ' E_人員配置F.企業CD = M_社員.企業CD ' +
					  ' and E_人員配置F.店舗CD = M_社員.店舗CD ' +
					  ' and E_人員配置F.社員CD = M_社員.社員CD ' +
					  @agstrWHERE_Jinin + 
					  ' and M_社員.社員区分 > 0 ' + 
					  ' group by E_人員配置F.店舗CD,E_人員配置F.年月日 ' + 
					  ' ) as a ' + 
					  ' group by a.店舗CD,a.年月日 '
	END
ELSE
	BEGIN
	SET @agstrQuery = 'INSERT INTO #Jinin_Tbl(' +
					  '店舗CD,年月日,社員労働時間,PA労働時間,日計' + 
					  ') ' + 
					  ' SELECT 店舗CD,年月日,社員H,PAH,(社員H + PAH) ' + 
					  ' FROM B_勤怠予定ﾃﾞｰﾀ ' + 
					 @agstrWHERE_Jinin 
	END

SET @intError = 0
EXEC(@agstrQuery) 
SET @intError = @@error 
IF @intError <> 0 RETURN 112

/*------------------------------------------------------------------------*/
/* 	     一時ﾃｰﾌﾞﾙへS_仕入伝票HFの情報を登録 				 		  */
/*------------------------------------------------------------------------*/
SET @agstrQuery = 'INSERT INTO #Shiire_Tbl(' +
				  '店舗CD,精算仕入日,店舗伝票合計金額' + 
				  ') ' + 
				  ' SELECT S_仕入伝票HF.店舗CD' + 
				  ' ,S_仕入伝票HF.精算仕入日' + 
				  ' ,sum(CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN -1*S_仕入伝票HF.店舗伝票合計金額 ELSE ' +
				  'S_仕入伝票HF.店舗伝票合計金額 END) as 店舗伝票合計金額 ' + 
				  ' FROM S_仕入伝票HF,M_店舗 ' +   
				  @agstrWHERE_Shiire + 
				  ' and ' + 
				  ' M_店舗.企業CD = S_仕入伝票HF.企業CD and M_店舗.店舗CD = S_仕入伝票HF.店舗CD ' +
				  ' group by S_仕入伝票HF.店舗CD,S_仕入伝票HF.精算仕入日 '

SET @intError = 0
EXEC(@agstrQuery) 
SET @intError = @@error 
IF @intError <> 0 RETURN 113

/*------------------------------------------------------------------------*/
/* 	     一時ﾃｰﾌﾞﾙへB_日別実働時間Fの情報を登録 				 		  */
/*------------------------------------------------------------------------*/
SET @agstrQuery = 'INSERT INTO #Jitudou_Tbl(' +
				  '店舗CD,年月日,社員労働時間,PA労働時間,日計' + 
				  ') ' + 
				  ' SELECT B_日別実働時間F.店舗CD' + 
				  ' ,B_日別実働時間F.年月日' + 
				  ' ,sum(B_日別実働時間F.社員実労H) as 社員労働時間 ' + 
				  ' ,sum(B_日別実働時間F.PA実労H) as PA労働時間 ' + 
				  ' ,sum(B_日別実働時間F.社員実労H + B_日別実働時間F.PA実労H) as 日計 ' + 
				  ' FROM B_日別実働時間F ' +
  				  'inner join M_店舗 on ' +
				  'B_日別実働時間F.企業CD = M_店舗.企業CD  ' +
				  'AND B_日別実働時間F.店舗CD = M_店舗.店舗CD ' +
				  @agstrWHERE_Jitudou + 
				  ' group by B_日別実働時間F.店舗CD,B_日別実働時間F.年月日 '

SET @intError = 0
EXEC(@agstrQuery) 
SET @intError = @@error 
IF @intError <> 0 RETURN 113

/*------------------------------------------------------------------------*/
/* 	              WKﾃｰﾌﾞﾙより該当店舗を取得 	 		      			  */
/*------------------------------------------------------------------------*/
DECLARE csrTenpo CURSOR FOR
SELECT a.店舗CD,a.店舗名称
FROM 
(SELECT 
	店舗CD,店舗名称 
FROM 
	#YOJITSU_Tbl
UNION
SELECT 
	店舗CD,店舗名称 
FROM 
	#JITSU_ZEN_Tbl
) as a
GROUP BY 
	a.店舗CD,a.店舗名称
ORDER BY 
	a.店舗CD,a.店舗名称

/* カーソルを開く */
OPEN csrTenpo

/* レコードデータの読込 */
FETCH NEXT FROM csrTenpo INTO
	@numTenpoCd_WK,@vcrTenpoNm_WK

/* 件数分繰り返す */
WHILE @@FETCH_STATUS <> -1
BEGIN
	/*------------------------------------------------------------------------*/
	/* 	              WKﾃｰﾌﾞﾙに売上日、週CD、曜日区分を登録 	 		      */
	/*------------------------------------------------------------------------*/
	SET @intIdx = 0
	SET @numDayCnt = DATEDIFF(d,@vcrTaisyobi_From,@vcrTaisyobi_To) + 1
	SET @vcrSyuCd_WK = @vcrSyuCd
	SET @numSyuCnt = 0
	SET @numSyuCntIdx = 0

	IF @numSyuYobi <= datepart(w,@vcrTaisyobi_From)
		SET @intIdx2 = datepart(w,@vcrTaisyobi_From) - @numSyuYobi
	ELSE
		SET @intIdx2 = 7- (@numSyuYobi-(datepart(w,@vcrTaisyobi_From)))

	WHILE @intIdx < @numDayCnt
	BEGIN
		SET @vcrUriDate = SUBSTRING(REPLACE(CONVERT(varchar,DATEADD (Day,@intIdx,@vcrTaisyobi_From),120),'-','/'),1,10)
		SET @vcrUriDate_Zen = SUBSTRING(REPLACE(CONVERT(varchar,DATEADD (Day,@intIdx,@vcrTaisyobiZen_From),120),'-','/'),1,10)

		IF @intIdx2 = 7 
		BEGIN
			SET @intIdx2 = 0
			IF @vcrSyuSyonichi_Next = @vcrUriDate
				SET @vcrSyuCd_WK = '01' 
			ELSE
				SET @vcrSyuCd_WK = RIGHT('00'+CONVERT(varchar,CONVERT(numeric,@vcrSyuCd_WK)+1),2) 
		END

		IF  @numSyuCntIdx = 7
		BEGIN
			SET @numSyuCnt = @numSyuCnt + 1
			SET @numSyuCntIdx = 0
		END

		SET @numYobiKbn = datepart(w,@vcrUriDate)		

		SET @intError = 0
		INSERT INTO WA_店舗別日次予実表( 
			SESSIONID,作成日時,企業CD,店舗CD,店舗名称,売上日,天候,週CD,週番号,曜日区分
		   ,予算金額,実績金額,前年売上日,前年実績金額,予算社員労働時間,予算PA労働時間,予算日計
			,実績社員労働時間,実績PA労働時間,実績日計,仕入金額,実績客数
	    )VALUES( 
			@SessionID
		   ,@SakuseiYMD
		   ,@KigyoCd
		   ,CONVERT(varchar,@numTenpoCd_WK)
		   ,@vcrTenpoNm_WK		
		   ,@vcrUriDate
          	   ,0
		   ,@vcrSyuCd_WK,@numSyuCnt
		   ,CONVERT(varchar,@numYobiKbn)
		   ,0,0
		   ,right(@vcrUriDate_Zen,5)
		   ,0,0,0,0,0,0,0,0,0
		)		
		SET @intError = @@error 
		IF @intError <> 0 RETURN 111

		SET	@intIdx = @intIdx + 1
		SET	@intIdx2 = @intIdx2 + 1
		SET 	@numSyuCntIdx = @numSyuCntIdx + 1
	END
	/* レコードデータの読込 */
	FETCH NEXT FROM csrTenpo INTO
		@numTenpoCd_WK,@vcrTenpoNm_WK
END

/* カーソルを閉じる */
Close csrTenpo
/* カーソルを削除 */
DEALLOCATE csrTenpo

/*------------------------------------------------------------------------*/
/* 	                 WKﾃｰﾌﾞﾙへ予算、実績の情報を登録 		 		      */
/*------------------------------------------------------------------------*/
DECLARE csrYojitsu CURSOR FOR
SELECT
	店舗CD,売上日
   ,天候,予算金額
   ,実績客数,実績金額
FROM 
	#YOJITSU_Tbl
ORDER BY 
	店舗CD,売上日

/* カーソルを開く */
OPEN csrYojitsu

/* レコードデータの読込 */
FETCH NEXT FROM csrYojitsu INTO
	@numTenpoCd,@vcrUriDate
   ,@numTenkiKbn,@numY_Kingaku
   ,@numJ_Kyakusu,@numJ_Kingaku

/* 件数分繰り返す */
WHILE @@FETCH_STATUS <> -1
BEGIN
	SET @intError = 0
	UPDATE 
		WA_店舗別日次予実表
	SET 
			天候 =	@numTenkiKbn
   		,予算金額 = @numY_Kingaku
	,実績客数 = @numJ_Kyakusu
       ,実績金額 = @numJ_Kingaku
	WHERE
		SESSIONID = @SessionID
	    and 作成日時 = @SakuseiYMD
		and 企業CD = @KigyoCd
		and 店舗CD = @numTenpoCd 
		and 売上日 = @vcrUriDate 
		
	SET @intError = @@error 
	IF @intError <> 0 RETURN 111

	/* レコードデータの読込 */
	FETCH NEXT FROM csrYojitsu INTO
	@numTenpoCd,@vcrUriDate
   ,@numTenkiKbn,@numY_Kingaku
   ,@numJ_Kyakusu,@numJ_Kingaku
END

/* カーソルを閉じる */
Close csrYojitsu
/* カーソルを削除 */
DEALLOCATE csrYojitsu

/*------------------------------------------------------------------------*/
/* 	                 WKﾃｰﾌﾞﾙへ前年実績の情報を登録 		 		      		*/
/*------------------------------------------------------------------------*/
DECLARE csrJitsu_Zen CURSOR FOR
SELECT
	店舗CD,週CD,曜日区分
   ,前年売上日,前年実績金額
FROM 
	#JITSU_ZEN_Tbl
ORDER BY 
	店舗CD,週CD,曜日区分

/* カーソルを開く */
OPEN csrJitsu_Zen

/* レコードデータの読込 */
FETCH NEXT FROM csrJitsu_Zen INTO
	@numTenpoCd,@vcrSyuCd_WK,@numYobiKbn
   ,@vcrUriDate_Zen,@numZJ_Kingaku

/* 件数分繰り返す */
WHILE @@FETCH_STATUS <> -1
BEGIN
	SET @intError = 0
	UPDATE 
		WA_店舗別日次予実表
	SET 
   		前年実績金額 = @numZJ_Kingaku
	WHERE
		SESSIONID = @SessionID
	    and 作成日時 = @SakuseiYMD
		and 企業CD = @KigyoCd
		and 店舗CD = @numTenpoCd 
		and 曜日区分 = @numYobiKbn
		and 前年売上日 = right(@vcrUriDate_Zen,5)
		
	SET @intError = @@error 
	IF @intError <> 0 RETURN 111

	/* レコードデータの読込 */
	FETCH NEXT FROM csrJitsu_Zen INTO
		@numTenpoCd,@vcrSyuCd_WK,@numYobiKbn
	   ,@vcrUriDate_Zen,@numZJ_Kingaku
END

/* カーソルを閉じる */
Close csrJitsu_Zen
/* カーソルを削除 */
DEALLOCATE csrJitsu_Zen


/*------------------------------------------------------------------------*/
/* 	                 WKﾃｰﾌﾞﾙへ人員配置の情報を登録 		 		      		*/
/*------------------------------------------------------------------------*/
DECLARE csrJinin CURSOR FOR
SELECT
	店舗CD,年月日
   ,社員労働時間,PA労働時間,日計
FROM 
	#Jinin_Tbl
ORDER BY 
	店舗CD,年月日


/* カーソルを開く */
OPEN csrJinin

/* レコードデータの読込 */
FETCH NEXT FROM csrJinin INTO
	@numTenpoCd,@vcrUriDate,@numSyainTime
   ,@numPATime,@numNikkei

/* 件数分繰り返す */
WHILE @@FETCH_STATUS <> -1
BEGIN
	SET @intError = 0
	UPDATE 
		WA_店舗別日次予実表
	SET 
   		予算社員労働時間 =@numSyainTime
   	  	 ,予算PA労働時間 = @numPATime
		,予算日計 =@numNikkei
	WHERE
		SESSIONID = @SessionID
	          and 作成日時 = @SakuseiYMD
		and 企業CD = @KigyoCd
		and 店舗CD = @numTenpoCd 
		and 売上日 = @vcrUriDate 
		
	SET @intError = @@error 
	IF @intError <> 0 RETURN 113


	/* レコードデータの読込 */
	FETCH NEXT FROM csrJinin INTO
		@numTenpoCd,@vcrUriDate,@numSyainTime
	   ,@numPATime,@numNikkei
END

/* カーソルを閉じる */
Close csrJinin
/* カーソルを削除 */
DEALLOCATE csrJinin


/*------------------------------------------------------------------------*/
/* 	                WKﾃｰﾌﾞﾙへ仕入情報を登録 		 			      		*/
/*------------------------------------------------------------------------*/
DECLARE csrShiire CURSOR FOR
SELECT
	店舗CD,精算仕入日
	,店舗伝票合計金額
FROM 
	#Shiire_Tbl
ORDER BY 
	店舗CD,精算仕入日

/* カーソルを開く */
OPEN csrShiire

/* レコードデータの読込 */
FETCH NEXT FROM csrShiire INTO
	@numTenpoCd,@vcrShiireDate
	,@numShiireKingaku

/* 件数分繰り返す */
WHILE @@FETCH_STATUS <> -1
BEGIN
	SET @intError = 0
	UPDATE 
		WA_店舗別日次予実表
	SET 
   	  	仕入金額 = @numShiireKingaku
	WHERE
		SESSIONID = @SessionID
	          and 作成日時 = @SakuseiYMD
		and 企業CD = @KigyoCd
		and 店舗CD = @numTenpoCd 
		and 売上日 = @vcrShiireDate 
		
	SET @intError = @@error 
	IF @intError <> 0 RETURN 111

	/* レコードデータの読込 */
	FETCH NEXT FROM csrShiire INTO
		@numTenpoCd,@vcrShiireDate,@numShiireKingaku
END

/* カーソルを閉じる */
Close csrShiire
/* カーソルを削除 */
DEALLOCATE csrShiire



/*------------------------------------------------------------------------*/
/* 	                 WKﾃｰﾌﾞﾙへ日別実働の情報を登録 		 		      		*/
/*------------------------------------------------------------------------*/
DECLARE csrJiturou CURSOR FOR
SELECT
	店舗CD,年月日
   ,社員労働時間,PA労働時間,日計
FROM 
	#Jitudou_Tbl
ORDER BY 
	店舗CD,年月日


/* カーソルを開く */
OPEN csrJiturou

/* レコードデータの読込 */
FETCH NEXT FROM csrJiturou INTO
	@numTenpoCd,@vcrUriDate,@numSyainTime
   ,@numPATime,@numNikkei

/* 件数分繰り返す */
WHILE @@FETCH_STATUS <> -1
BEGIN
	SET @intError = 0
	UPDATE 
		WA_店舗別日次予実表
	SET 
   		実績社員労働時間 =@numSyainTime
   	  	 ,実績PA労働時間 = @numPATime
		,実績日計 =@numNikkei
	WHERE
		SESSIONID = @SessionID
	          and 作成日時 = @SakuseiYMD
		and 企業CD = @KigyoCd
		and 店舗CD = @numTenpoCd 
		and 売上日 = @vcrUriDate 
		
	SET @intError = @@error 
	IF @intError <> 0 RETURN 113


	/* レコードデータの読込 */
	FETCH NEXT FROM csrJiturou INTO
		@numTenpoCd,@vcrUriDate,@numSyainTime
	   ,@numPATime,@numNikkei
END

/* カーソルを閉じる */
Close csrJiturou
/* カーソルを削除 */
DEALLOCATE csrJiturou






GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

