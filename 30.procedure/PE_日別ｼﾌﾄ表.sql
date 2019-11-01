SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP PROCEDURE PE_日別ｼﾌﾄ表
GO

CREATE  PROCEDURE PE_日別ｼﾌﾄ表
	 @KigyoCd 		numeric(8,0)		/* 企業CD */
	,@TempCd 		numeric(8,0)		/* 店舗CD */
	,@SyainCd 		numeric(8,0)		/* 社員CD */
	,@SyainKbn 		int			/* 社員区分 */
	,@vcrTaisyobi  		varchar(10) 		/* 対象日 */
	,@vcrYoteiJikan  	varchar(1) 		/* 予定時間表示ﾌﾗｸﾞ */
	,@SessionID 		varchar(20)		/* ｾｯｼｮﾝID */
	,@SakuseiYMD 		varchar(19)		/* 作成日時 */
AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PE_日別ｼﾌﾄ表
//  版数		: 001
//  機能概要	: 日別ｼﾌﾄ表用WKﾃｰﾌﾞﾙの作成
//  引数		: 
//  戻り値		:
//  備考		:
//  更新履歴　	: 2001/12/11 Rev1.0.0 by 西村
//  	          : 2007/04/11 予定時間表示ﾌﾗｸﾞの登録追加 飯塚
/⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*---------------*/
/*	定義	 */
/*---------------*/
/* 共通変数 */
DECLARE @intRecCnt		int							/* ﾜｰｸﾃｰﾌﾞﾙに作成されたﾚｺｰﾄﾞ数 */
DECLARE @numChkCd	 	numeric(8,0)				/* 存在チェック用 */
DECLARE @intError		int							/* ｴﾗｰｺｰﾄﾞ */
DECLARE @agstrQuery 		nvarchar(4000)			/* SQL文 */
DECLARE @agstrWHERE_JIN 	nvarchar(4000)			/* WHERE句 */
DECLARE @agstrWHERE_SIFT 	nvarchar(4000)			/* WHERE句 */
DECLARE @agstrWHERE_SYAIN 	nvarchar(4000)			/* WHERE句 */
/* Work編集用 */
DECLARE @W_agnumTempcd 		numeric(8,0)			/* 店舗CD */
DECLARE @W_agnumBusyocd 	numeric(8,0)			/* 部署CD */
DECLARE @W_agnumSyaincd 	numeric(8,0)			/* 社員CD */
DECLARE @W_agstrYmd		varchar(10)			/* 年月日 */
DECLARE @W_agstrTempnm 		varchar(50)			/* 店舗名称 */
DECLARE @W_agstrBusyonm		varchar(30)			/* 部署名称 */
DECLARE @W_agstrSyainnm		varchar(20)			/* 社員名称 */
DECLARE @W_agnumTimes 		numeric(4,2)			/* 労働時間 */
DECLARE @W_agstrStr 		varchar(5)			/* 出勤時間*/
DECLARE @W_agstrEnd 		varchar(5)			/* 退勤時間*/
DECLARE @W_agnumKinKbn 	        int				/* 出勤区分 */

/*ｶｰｿﾙ用(人員配置ﾌｧｲﾙ・ｼﾌﾄ申請F・社員M)*/
DECLARE @num_Tempcd 		numeric(8,0)			/* 店舗CD */
DECLARE @num_Busyocd 		numeric(8,0)			/* 部署CD */
DECLARE @num_Syaincd 		numeric(8,0)			/* 社員CD */
DECLARE @vcr_Ymd		varchar(10)			/* 年月日 */
DECLARE @num_Tempnm 		varchar(50)			/* 店舗名称 */
DECLARE @num_Busyonm 		varchar(30)			/* 部署名称 */
DECLARE @num_Syainnm 		varchar(20)			/* 社員名称 */
DECLARE @vcr_TimeStr		varchar(5)			/* 出勤時間 */
DECLARE @vcr_TimeEnd		varchar(5)			/* 退勤時間 */
DECLARE @vcr_Times		int				/* 労働時間 */
DECLARE @vcr_HYmd		varchar(10)			/* 祝祭日 */
DECLARE @vcr_Youbi		int				/* 曜日 */

DECLARE @num_SyainKbn		int				/* 社員区分 */
DECLARE @vcr_NyusyaYmd		varchar(10)			/* 入社年月日*/
DECLARE @vcr_TaisyaYmd		varchar(10)			/* 退社年月日*/
DECLARE @vcr_TimeKbn0		int				/* 出勤区分0 */
DECLARE @vcr_TimeStr0		varchar(5)			/* 出勤時間0 */
DECLARE @vcr_TimeEnd0		varchar(5)			/* 退勤時間0 */
DECLARE @vcr_TimeKbn1		int				/* 出勤区分1 */
DECLARE @vcr_TimeStr1		varchar(5)			/* 出勤時間1 */
DECLARE @vcr_TimeEnd1		varchar(5)			/* 退勤時間1 */
DECLARE @vcr_TimeKbn2		int				/* 出勤区分2 */
DECLARE @vcr_TimeStr2		varchar(5)			/* 出勤時間2 */
DECLARE @vcr_TimeEnd2		varchar(5)			/* 退勤時間2 */
DECLARE @vcr_TimeKbn3		int				/* 出勤区分3 */
DECLARE @vcr_TimeStr3		varchar(5)			/* 出勤時間3 */
DECLARE @vcr_TimeEnd3		varchar(5)			/* 退勤時間3 */
DECLARE @vcr_TimeKbn4		int				/* 出勤区分4 */
DECLARE @vcr_TimeStr4		varchar(5)			/* 出勤時間4 */
DECLARE @vcr_TimeEnd4		varchar(5)			/* 退勤時間4 */
DECLARE @vcr_TimeKbn5		int				/* 出勤区分5 */
DECLARE @vcr_TimeStr5		varchar(5)			/* 出勤時間5 */
DECLARE @vcr_TimeEnd5		varchar(5)			/* 退勤時間5 */
DECLARE @vcr_TimeKbn6		int				/* 出勤区分6 */
DECLARE @vcr_TimeStr6		varchar(5)			/* 出勤時間6 */
DECLARE @vcr_TimeEnd6		varchar(5)			/* 退勤時間6 */
DECLARE @vcr_TimeKbn7		int				/* 出勤区分7 */
DECLARE @vcr_TimeStr7		varchar(5)			/* 出勤時間7 */
DECLARE @vcr_TimeEnd7		varchar(5)			/* 退勤時間7 */
/*社員M格納用*/
CREATE TABLE #SYAIN_Tbl(
   社員CD		numeric(8,0)
   ,社員名称  		varchar(20)
   ,社員区分		int
   ,入社年月日		varchar(10)
   ,退社年月日		varchar(10)
   ,出勤区分0		int
   ,出勤時間0		varchar(5)
   ,退勤時間0		varchar(5)
   ,出勤区分1		int
   ,出勤時間1		varchar(5)
   ,退勤時間1		varchar(5)
   ,出勤区分2		int
   ,出勤時間2		varchar(5)
   ,退勤時間2		varchar(5)
   ,出勤区分3		int
   ,出勤時間3		varchar(5)
   ,退勤時間3		varchar(5)
   ,出勤区分4		int
   ,出勤時間4		varchar(5)
   ,退勤時間4		varchar(5)
   ,出勤区分5		int
   ,出勤時間5		varchar(5)
   ,退勤時間5		varchar(5)
   ,出勤区分6		int
   ,出勤時間6		varchar(5)
   ,退勤時間6		varchar(5)
   ,出勤区分7		int
   ,出勤時間7		varchar(5)
   ,退勤時間7		varchar(5)
   ,店舗CD		numeric(4,0)
   ,部署CD		numeric(8,0)
   ,店舗名称  		varchar(30)
   ,部署名称  		varchar(50)
   ,祝祭日		varchar(10)
   ,曜日		varchar(2)
)
/*-----------------------*/
/*	初期処理	 */
/*-----------------------*/

BEGIN TRANSACTION		/* トランザクション */	

/* WHERE句作成 */
SET @agstrWHERE_JIN = ' WHERE E_人員配置F.企業CD = ' + CONVERT(varchar,@KigyoCd) + 
				' AND E_人員配置F.年月日 = + ' + '''' + @vcrTaisyobi + '''' + 
				' AND E_人員配置F.勤務区分 IN (0,1)'
SET @agstrWHERE_SIFT = ' WHERE E_ｼﾌﾄ申請F.企業CD = ' + CONVERT(varchar,@KigyoCd) + 
				' AND E_ｼﾌﾄ申請F.年月日 = + ' + '''' + @vcrTaisyobi  + '''' +
				' AND E_ｼﾌﾄ申請F.勤務区分 IN (0,1)'
SET @agstrWHERE_SYAIN = ' WHERE M_社員.企業CD = ' + CONVERT(varchar,@KigyoCd)
IF @TempCd <> 0 
    BEGIN
	SET @agstrWHERE_JIN = @agstrWHERE_JIN + 
				' AND E_人員配置F.店舗CD = ' + CONVERT(varchar,@TempCd) 
	SET @agstrWHERE_SIFT = @agstrWHERE_SIFT + 
				' AND E_ｼﾌﾄ申請F.店舗CD = ' + CONVERT(varchar,@TempCd) 
    END
IF @SyainCd <> 0 
    BEGIN
	SET @agstrWHERE_JIN = @agstrWHERE_JIN + 
				' AND E_人員配置F.社員CD = ' + CONVERT(varchar,@SyainCd)
	SET @agstrWHERE_SIFT = @agstrWHERE_SIFT + 
				' AND E_ｼﾌﾄ申請F.社員CD = ' + CONVERT(varchar,@SyainCd)
	SET @agstrWHERE_SYAIN = @agstrWHERE_SYAIN + 
				' AND M_社員.社員CD = ' + CONVERT(varchar,@SyainCd)
    END
IF @SyainKbn = 0 
    BEGIN
	SET @agstrWHERE_JIN = @agstrWHERE_JIN + 
				' AND M_社員.社員区分 = ' + CONVERT(varchar,@SyainKbn)
	SET @agstrWHERE_SIFT = @agstrWHERE_SIFT + 
				' AND M_社員.社員区分 = ' + CONVERT(varchar,@SyainKbn)
	SET @agstrWHERE_SYAIN = @agstrWHERE_SYAIN + 
				' AND M_社員.社員区分 = ' + CONVERT(varchar,@SyainKbn)
    END
ELSE 
    BEGIN
	IF @SyainKbn <> 2 
            BEGIN
		SET @agstrWHERE_JIN = @agstrWHERE_JIN + ' AND M_社員.社員区分 <> 0'
		SET @agstrWHERE_SIFT = @agstrWHERE_SIFT + ' AND M_社員.社員区分 <> 0'
		SET @agstrWHERE_SYAIN = @agstrWHERE_SYAIN + ' AND M_社員.社員区分 <> 0' 
    	    END
    END
/*-----------------------*/
/*	主処理	 	 */
/*-----------------------*/
/*------------------------------------------------------------------------*/
/*    ①ﾜｰｸﾃｰﾌﾞﾙへE_人員配置Fの情報をInsert 	 		  	  */
/*	応援者ﾃﾞｰﾀもあるため必要な社員ﾏｽﾀ情報(氏名・社員区分)も更新する   */
/*------------------------------------------------------------------------*/
SET @agstrQuery = 'INSERT INTO WE_日別ｼﾌﾄ表(' + 
			'SESSIONID,作成日時,企業CD,店舗CD,店舗名称,部署CD,部署名称,社員CD,社員名称,年月日' + 
			',出力元区分,社員区分,勤務区分' + 
			',出勤時間,退勤時間,労働時間,人件費,予定時間表示ﾌﾗｸﾞ)' + 
		' SELECT ' + '''' + @SessionID + '''' + ',' + '''' + @SakuseiYMD + '''' +
			',' + CONVERT(varchar,@KigyoCd) + 
			',E_人員配置F.店舗CD,M_店舗.店舗名称' + 
			',E_人員配置F.部署CD,M_部署.部署名称' + 
			',E_人員配置F.社員CD,M_社員.氏名,E_人員配置F.年月日' + 
			',1,M_社員.社員区分,E_人員配置F.勤務区分' + 
			',E_人員配置F.出勤時間,E_人員配置F.退勤時間' + 
			',E_人員配置F.労働時間,E_人員配置F.人件費' + 
			',' + CONVERT(varchar,@vcrYoteiJikan) + 
		' FROM' + 
			' ((E_人員配置F LEFT JOIN M_店舗 ON' + 
			' (E_人員配置F.企業CD = M_店舗.企業CD AND E_人員配置F.店舗CD = M_店舗.店舗CD)) ' + 
			' LEFT JOIN M_部署 ON' + 
			' (E_人員配置F.企業CD = M_部署.企業CD AND E_人員配置F.部署CD = M_部署.部署CD))' + 
			' LEFT JOIN M_社員 ON' +
			' (E_人員配置F.企業CD = M_社員.企業CD AND E_人員配置F.社員CD = M_社員.社員CD) ' +
		@agstrWHERE_JIN 

EXEC(@agstrQuery) 
IF @@error <> 0 GOTO Error_RollBack
/*------------------------------------------------------------------------*/
/*    ②ﾜｰｸﾃｰﾌﾞﾙへE_ｼﾌﾄ申請Fの情報をInsert 			  	  */
/*	応援者ﾃﾞｰﾀもあるため必要な社員ﾏｽﾀ情報(氏名・社員区分)も更新する   */
/*------------------------------------------------------------------------*/
SET @agstrQuery = 'INSERT INTO WE_日別ｼﾌﾄ表(' + 
			'SESSIONID,作成日時,企業CD,店舗CD,店舗名称,部署CD,部署名称,社員CD,社員名称,年月日' + 
			',出力元区分,社員区分,勤務区分' + 
			',出勤時間,退勤時間,労働時間,人件費,予定時間表示ﾌﾗｸﾞ)' + 
		' SELECT ' + '''' + @SessionID + '''' + ',' + '''' + @SakuseiYMD + '''' +
			',' + CONVERT(varchar,@KigyoCd) + 
			',E_ｼﾌﾄ申請F.店舗CD,M_店舗.店舗名称' + 
			',E_ｼﾌﾄ申請F.部署CD,M_部署.部署名称' + 
			',E_ｼﾌﾄ申請F.社員CD,M_社員.氏名,E_ｼﾌﾄ申請F.年月日' + 
			',2,M_社員.社員区分,E_ｼﾌﾄ申請F.勤務区分' + 
			',E_ｼﾌﾄ申請F.出勤時間,E_ｼﾌﾄ申請F.退勤時間' + 
			',0,0' + 
			',' + CONVERT(varchar,@vcrYoteiJikan) + 
		' FROM' + 
			' ((E_ｼﾌﾄ申請F LEFT JOIN M_店舗 ON' + 
			' (E_ｼﾌﾄ申請F.企業CD = M_店舗.企業CD AND E_ｼﾌﾄ申請F.店舗CD = M_店舗.店舗CD))' + 
			' LEFT JOIN M_社員 ON' +
			' (E_ｼﾌﾄ申請F.企業CD = M_社員.企業CD AND E_ｼﾌﾄ申請F.社員CD = M_社員.社員CD))' +
			' LEFT JOIN M_部署 ON' +
			' (E_ｼﾌﾄ申請F.企業CD = M_部署.企業CD AND E_ｼﾌﾄ申請F.部署CD = M_部署.部署CD)' +
		@agstrWHERE_SIFT
/*PRINT @agstrQuery*/
EXEC(@agstrQuery) 
IF @@error <> 0 GOTO Error_RollBack
/*------------------------------------------------------------------------*/
/*    ③一時ﾃｰﾌﾞﾙへM_社員の情報をInsert 			  	  */
/*------------------------------------------------------------------------*/
SET @agstrQuery = 'INSERT INTO #SYAIN_Tbl(' +
			'社員CD,社員名称,社員区分,入社年月日,退社年月日' +
			',出勤区分0,出勤時間0,退勤時間0,出勤区分1,出勤時間1,退勤時間1' + 
			',出勤区分2,出勤時間2,退勤時間2,出勤区分3,出勤時間3,退勤時間3' + 
			',出勤区分4,出勤時間4,退勤時間4,出勤区分5,出勤時間5,退勤時間5' + 
			',出勤区分6,出勤時間6,退勤時間6,出勤区分7,出勤時間7,退勤時間7' + 
			',店舗CD,部署CD,店舗名称,部署名称,祝祭日,曜日)' +
	   	' SELECT 社員F.社員CD,社員F.氏名,社員F.社員区分,社員F.入社年月日,社員F.退社年月日' +
			',社員F.出勤区分0,社員F.出勤時間開始0,社員F.出勤時間終了0' +
			',社員F.出勤区分1,社員F.出勤時間開始1,社員F.出勤時間終了1' +
			',社員F.出勤区分2,社員F.出勤時間開始2,社員F.出勤時間終了2' +
			',社員F.出勤区分3,社員F.出勤時間開始3,社員F.出勤時間終了3' +
			',社員F.出勤区分4,社員F.出勤時間開始4,社員F.出勤時間終了4' +
			',社員F.出勤区分5,社員F.出勤時間開始5,社員F.出勤時間終了5' +
			',社員F.出勤区分6,社員F.出勤時間開始6,社員F.出勤時間終了6' +
			',社員F.出勤区分7,社員F.出勤時間開始7,社員F.出勤時間終了7' +
			',社員F.所属店舗CD AS 店舗CD,社員F.所属部署CD AS 部署CD' +
			',M_店舗.店舗名称,M_部署.部署名称' +
			',M_祝祭日.年月日 祝祭日,DATEPART(w,' + '''' + @vcrTaisyobi + '''' + ') 曜日' +
			' FROM' +
			' (SELECT M_社員.*' +
			',CASE WHEN' +
				' M_社員.新店舗開始日 IS NULL OR M_社員.新店舗開始日 = ' + '''' + '9999/99/99' + '''' + 
				' OR M_社員.新店舗開始日 > ' + '''' + @vcrTaisyobi + '''' +
			' THEN M_社員.店舗CD ELSE M_社員.新店舗CD END AS 所属店舗CD' +
			',CASE WHEN' +
				' M_社員.新店舗開始日 IS NULL OR M_社員.新店舗開始日 = ' + '''' + '9999/99/99' + '''' + 
				' OR M_社員.新店舗開始日 > ' + '''' + @vcrTaisyobi + '''' +
			' THEN M_社員.部署CD ELSE M_社員.新部署CD END AS 所属部署CD' +
		   	' FROM M_社員' + @agstrWHERE_SYAIN + ') AS 社員F' +
	   		' LEFT JOIN M_店舗 ON' +
			' 社員F.企業CD = M_店舗.企業CD AND 社員F.所属店舗CD = M_店舗.店舗CD'+
	   		' LEFT JOIN M_部署 ON' +
			' 社員F.企業CD = M_部署.企業CD AND 社員F.所属部署CD = M_部署.部署CD'+
			' LEFT JOIN M_祝祭日 ON' +
			' (M_祝祭日.年月日 = ' + '''' + @vcrTaisyobi + '''' + ')'
/*PRINT @agstrQuery*/
EXEC(@agstrQuery) 
IF @@error <> 0 GOTO Error_RollBack
/*------------------------------------------------------------------------*/
/*    ④ｼﾌﾄ申請Fに対象日のﾚｺｰﾄﾞがない場合、ﾜｰｸﾃｰﾌﾞﾙに対象日に所属している */
/*	店舗・部署のﾚｺｰﾄﾞをInsert	  				  */
/*	その場合、出勤予定(kbn=0,1)の社員ﾚｺｰﾄﾞのみ作成する		  */
/*------------------------------------------------------------------------*/
/* カーソル作成 */
DECLARE csrSyainM CURSOR FOR
	   SELECT 社員CD,社員名称,社員区分,入社年月日,退社年月日
		,出勤区分0,出勤時間0,退勤時間0,出勤区分1,出勤時間1,退勤時間1
		,出勤区分2,出勤時間2,退勤時間2,出勤区分3,出勤時間3,退勤時間3
		,出勤区分4,出勤時間4,退勤時間4,出勤区分5,出勤時間5,退勤時間5
		,出勤区分6,出勤時間6,退勤時間6,出勤区分7,出勤時間7,退勤時間7
		,店舗CD,部署CD,店舗名称,部署名称
		,祝祭日,曜日
	  FROM #SYAIN_Tbl
	  ORDER BY 社員CD
/* カーソルOPEN */
OPEN csrSyainM
/* レコードデータの読込 */
FETCH NEXT FROM csrSyainM INTO
	@num_Syaincd,@num_Syainnm,@num_SyainKbn,@vcr_NyusyaYmd,@vcr_TaisyaYmd
	,@vcr_TimeKbn0,@vcr_TimeStr0,@vcr_TimeEnd0
	,@vcr_TimeKbn1,@vcr_TimeStr1,@vcr_TimeEnd1
	,@vcr_TimeKbn2,@vcr_TimeStr2,@vcr_TimeEnd2
	,@vcr_TimeKbn3,@vcr_TimeStr3,@vcr_TimeEnd3
	,@vcr_TimeKbn4,@vcr_TimeStr4,@vcr_TimeEnd4
	,@vcr_TimeKbn5,@vcr_TimeStr5,@vcr_TimeEnd5
	,@vcr_TimeKbn6,@vcr_TimeStr6,@vcr_TimeEnd6
	,@vcr_TimeKbn7,@vcr_TimeStr7,@vcr_TimeEnd7
	,@num_Tempcd,@num_Busyocd,@num_Tempnm,@num_Busyonm
	,@vcr_HYmd,@vcr_Youbi
/* 件数分繰り返す */
WHILE @@FETCH_STATUS <> -1
    BEGIN
	/*出勤時間・退勤時間*/
	/* 祝祭日の時(M_祝祭日にﾚｺｰﾄﾞが存在する時)  */
	IF @vcr_HYmd IS NOT NULL
	    BEGIN
		SET @W_agnumKinKbn = @vcr_TimeKbn7
		SET @W_agstrStr = @vcr_TimeStr7
		SET @W_agstrEnd = @vcr_TimeEnd7
	    END
	/* 祝祭日以外の時 */
	ELSE 
	    BEGIN
		/* 日曜日 */
		IF @vcr_Youbi = 1
		    BEGIN
			SET @W_agnumKinKbn = @vcr_TimeKbn0
			SET @W_agstrStr = @vcr_TimeStr0
			SET @W_agstrEnd = @vcr_TimeEnd0
		    END
		/* 月曜日 */
		ELSE IF @vcr_Youbi = 2
		    BEGIN
			SET @W_agnumKinKbn = @vcr_TimeKbn1
			SET @W_agstrStr = @vcr_TimeStr1
			SET @W_agstrEnd = @vcr_TimeEnd1
		    END
		/* 火曜日 */
		ELSE IF @vcr_Youbi = 3
		    BEGIN
			SET @W_agnumKinKbn = @vcr_TimeKbn2
			SET @W_agstrStr = @vcr_TimeStr2
			SET @W_agstrEnd = @vcr_TimeEnd2
		    END
		/* 水曜日 */
		ELSE IF @vcr_Youbi = 4
		    BEGIN
			SET @W_agnumKinKbn = @vcr_TimeKbn3
			SET @W_agstrStr = @vcr_TimeStr3
			SET @W_agstrEnd = @vcr_TimeEnd3
		    END
		/* 木曜日 */
		ELSE IF @vcr_Youbi = 5
		    BEGIN
			SET @W_agnumKinKbn = @vcr_TimeKbn4
			SET @W_agstrStr = @vcr_TimeStr4
			SET @W_agstrEnd = @vcr_TimeEnd4
		    END
		/* 金曜日 */
		ELSE IF @vcr_Youbi = 6
		    BEGIN
			SET @W_agnumKinKbn = @vcr_TimeKbn5
			SET @W_agstrStr = @vcr_TimeStr5
			SET @W_agstrEnd = @vcr_TimeEnd5
		    END
		/* 土曜日 */
		ELSE IF @vcr_Youbi = 7
		    BEGIN
			SET @W_agnumKinKbn = @vcr_TimeKbn6
			SET @W_agstrStr = @vcr_TimeStr6
			SET @W_agstrEnd = @vcr_TimeEnd6
		    END
	    END
	/*店舗指定ありの時は自店舗の社員ﾚｺｰﾄﾞﾚｺｰﾄﾞ、且つ*/
	/*出勤区分が出勤、且つ、入社している社員、且つ、退職者以外のﾚｺｰﾄﾞを抽出*/
	IF (@TempCd = 0 OR @TempCd <> 0 AND @TempCd = @num_Tempcd) AND
		@W_agnumKinKbn = 0 AND 
		@W_agstrStr <> '99:99' AND @W_agstrEnd <> '99:99' AND 
		(@vcr_NyusyaYmd IS NOT NULL AND @vcr_NyusyaYmd <> '' AND  
		@vcr_NyusyaYmd <= @vcrTaisyobi) AND
		(@vcr_TaisyaYmd IS NOT NULL AND @vcr_TaisyaYmd <> '' AND  
		@vcr_TaisyaYmd >= @vcrTaisyobi)
	    BEGIN
		/*ｼﾌﾄ申請Fに対象日のﾚｺｰﾄﾞがあるかﾁｪｯｸ*/
		/*どの店舗部署ででも申請されている時はﾜｰｸに社員M情報を作らない*/
		SET @numChkCd = NULL
		SELECT @numChkCd = 社員CD 
			FROM E_ｼﾌﾄ申請F
			WHERE 企業CD = @KigyoCd AND 社員CD = @num_Syaincd 
				AND 年月日 = @vcrTaisyobi
		IF @numChkCd IS NULL
		    BEGIN
			/*ﾜｰｸに社員M情報をInsert*/
		 	INSERT INTO WE_日別ｼﾌﾄ表(
				SESSIONID,作成日時,企業CD,店舗CD,店舗名称,部署CD,部署名称,社員CD,社員名称
				,年月日,出力元区分,社員区分,勤務区分
				,出勤時間,退勤時間,労働時間,人件費,予定時間表示ﾌﾗｸﾞ)
			VALUES(
				@SessionID,@SakuseiYMD,@KigyoCd,@num_Tempcd,@num_Tempnm,@num_Busyocd,@num_Busyonm
				,@num_Syaincd,@num_Syainnm
				,@vcrTaisyobi,3,@num_SyainKbn,@W_agnumKinKbn
				,@W_agstrStr,@W_agstrEnd,0,0,@vcrYoteiJikan)
	    	    END
	    END
	/* レコードデータの読込 */
	FETCH NEXT FROM csrSyainM INTO
		@num_Syaincd,@num_Syainnm,@num_SyainKbn,@vcr_NyusyaYmd,@vcr_TaisyaYmd
		,@vcr_TimeKbn0,@vcr_TimeStr0,@vcr_TimeEnd0
		,@vcr_TimeKbn1,@vcr_TimeStr1,@vcr_TimeEnd1
		,@vcr_TimeKbn2,@vcr_TimeStr2,@vcr_TimeEnd2
		,@vcr_TimeKbn3,@vcr_TimeStr3,@vcr_TimeEnd3
		,@vcr_TimeKbn4,@vcr_TimeStr4,@vcr_TimeEnd4
		,@vcr_TimeKbn5,@vcr_TimeStr5,@vcr_TimeEnd5
		,@vcr_TimeKbn6,@vcr_TimeStr6,@vcr_TimeEnd6
		,@vcr_TimeKbn7,@vcr_TimeStr7,@vcr_TimeEnd7
		,@num_Tempcd,@num_Busyocd,@num_Tempnm,@num_Busyonm
		,@vcr_HYmd,@vcr_Youbi
    END

/* カーソルCLOSE */
Close csrSyainM
/* カーソル削除 */
DEALLOCATE csrSyainM
/*------------------------------------------------------------------------*/
/*    ⑤ﾜｰｸﾃｰﾌﾞﾙの労働時間を計算	  	   	  		  */
/*	出力元区分:2 or 3 (ｼﾌﾄ申請・社員ﾏｽﾀ)のみUpdate		  	  */
/*------------------------------------------------------------------------*/
UPDATE WE_日別ｼﾌﾄ表
	SET 労働時間 = dbo.fn_GetTimes(出勤時間,退勤時間)
	WHERE 出力元区分 IN (2,3)
    	AND SESSIONID = @SessionID AND 作成日時 = @SakuseiYMD

/* コミット */
	COMMIT TRANSACTION
		
---=======================================================================
---    ⑥ﾜｰｸﾃｰﾌﾞﾙのﾚｺｰﾄﾞ数を返す	  	   	  		  					  
---		ｻｰﾊﾞｰがﾄﾗﾌｨｯｸ状態の時ﾌﾟﾛｼｰｼﾞｬ実行後にAsp側でﾜｰｸﾃｰﾌﾞﾙのﾚｺｰﾄﾞ数を	  
---		ｶｳﾝﾄすると0件となるため											  
---※新規作成時@@errorは[21502]が最大値なので、正常終了時は100000以上を戻す										  */
---=======================================================================
SELECT @intRecCnt = COUNT(*) FROM WE_日別ｼﾌﾄ表
	WHERE SESSIONID = @SessionID AND 作成日時 = @SakuseiYMD
		
/* 正常処理 */
	RETURN 100000 + @intRecCnt

/* エラー時処理 */
Error_RollBack:
	ROLLBACK TRANSACTION	/* ロールバック */

	RETURN @@error

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

