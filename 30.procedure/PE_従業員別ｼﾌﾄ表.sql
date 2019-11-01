if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PE_従業員別ｼﾌﾄ表]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PE_従業員別ｼﾌﾄ表]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO



CREATE    PROCEDURE PE_従業員別ｼﾌﾄ表
	 @KigyoCd 		numeric(8,0)		/* 企業CD */
	,@TempCd 		numeric(8,0)		/* 店舗CD */
	,@SyainCd 		numeric(8,0)		/* 社員CD */
	,@SyainKbn 		int			/* 社員区分 */
	,@vcrTaisyobi_From  	varchar(10) 		/* 対象日From */
	,@vcrTaisyobi_To  	varchar(10)   		/* 対象日To */
	,@SessionID 		varchar(20)		/* ｾｯｼｮﾝID */
	,@SakuseiYMD 		varchar(19)		/* 作成日時 */
AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PE_従業員別ｼﾌﾄ表
//  版数		: 001
//  機能概要	: 従業員別ｼﾌﾄ表用WKﾃｰﾌﾞﾙの作成
//  引数		: 
//  戻り値		:
//  備考		:
//  更新履歴　		: 2001/12/05 Rev1.0.0 by 西村
//			: 他店舗へ応援の社員情報も表示 2002/04/16 Rev1.1.0 by 中本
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
/* Work編集用 */
DECLARE @W_agnumTempcd 		numeric(8,0)			/* 店舗CD */
DECLARE @W_agnumSyaincd 	numeric(8,0)			/* 社員CD */
DECLARE @W_agstrYmd		varchar(10)					/* 年月日 */
DECLARE @W_agstrTempnm 		varchar(50)				/* 店舗名称 */
DECLARE @W_agstrSyainnm		varchar(20)				/* 社員名称 */
DECLARE @W_agnumSyainKbn	int					/* 社員区分 */
DECLARE @W_agnumTimes 		numeric(4,2)			/* 労働時間 */
DECLARE @W_agstrStr 		varchar(5)			/* 出勤時間*/
DECLARE @W_agstrEnd 		varchar(5)			/* 退勤時間*/
DECLARE @W_agnumJTempcd 	numeric(8,0)			/* 自店舗CD */
/*ｶｰｿﾙ用(人員配置ﾌｧｲﾙ・ｼﾌﾄ申請F)*/
DECLARE @num_Tempcd 		numeric(8,0)			/* 店舗CD */
DECLARE @num_Syaincd 		numeric(8,0)			/* 社員CD */
DECLARE @num_Syainkbn 		int				/* 社員区分 */
DECLARE @vcr_Ymd		varchar(10)			/* 年月日 */
DECLARE @num_Tempnm 		varchar(50)			/* 店舗名称 */
DECLARE @num_Syainnm 		varchar(20)			/* 社員名称 */
DECLARE @vcr_TimeStr		varchar(5)			/* 出勤時間 */
DECLARE @vcr_TimeEnd		varchar(5)			/* 出勤時間 */
DECLARE @vcr_Times		int				/* 労働時間 */
DECLARE @vcr_HYmd		varchar(10)			/* 祝祭日 */
DECLARE @vcr_Youbi		int				/* 曜日 */
DECLARE @num_JTempcd 		numeric(8,0)			/* 自店舗CD */
DECLARE @num_JTempnm 		varchar(50)			/* 自店舗名称 */
DECLARE @vcr_TimeStr0		varchar(5)			/* 出勤時間0 */
DECLARE @vcr_TimeEnd0		varchar(5)			/* 退勤時間0 */
DECLARE @vcr_TimeStr1		varchar(5)			/* 出勤時間1 */
DECLARE @vcr_TimeEnd1		varchar(5)			/* 退勤時間1 */
DECLARE @vcr_TimeStr2		varchar(5)			/* 出勤時間2 */
DECLARE @vcr_TimeEnd2		varchar(5)			/* 退勤時間2 */
DECLARE @vcr_TimeStr3		varchar(5)			/* 出勤時間3 */
DECLARE @vcr_TimeEnd3		varchar(5)			/* 退勤時間3 */
DECLARE @vcr_TimeStr4		varchar(5)			/* 出勤時間4 */
DECLARE @vcr_TimeEnd4		varchar(5)			/* 退勤時間4 */
DECLARE @vcr_TimeStr5		varchar(5)			/* 出勤時間5 */
DECLARE @vcr_TimeEnd5		varchar(5)			/* 退勤時間5 */
DECLARE @vcr_TimeStr6		varchar(5)			/* 出勤時間6 */
DECLARE @vcr_TimeEnd6		varchar(5)			/* 退勤時間6 */
DECLARE @vcr_TimeStr7		varchar(5)			/* 出勤時間7 */
DECLARE @vcr_TimeEnd7		varchar(5)			/* 退勤時間7 */

DECLARE @vcrSESSIONID	varchar(20)
DECLARE @vcrSakusei		varchar(19)
DECLARE @numTnpCd		numeric(4,0) 		
DECLARE @vcrTnpNm		varchar(50)		
DECLARE @numHaichiTnpCd	numeric(4,0) 		
DECLARE @vcrHaichiTnpNm	varchar(50)		
DECLARE @numHaichiBshCd	numeric(4,0)
DECLARE @vcrHaichiBshNm	varchar(50)		
DECLARE @numSynCd		numeric(8,0) 		
DECLARE @vcrSynNm		varchar(20)		
DECLARE @numSynKbn		numeric(1,0) 		
DECLARE @vcrYMD			varchar(10) 		
DECLARE @numSyuKbn		numeric(1,0) 		
DECLARE @numKnmKbn		numeric(1,0) 		
DECLARE @vcrSyuTime		varchar(5)
DECLARE @vcrTaTime		varchar(5)
DECLARE @mnyRoTime		money			
DECLARE @mnyJnknHi		money

/*-----------------------*/
/*	初期処理	 */
/*-----------------------*/

BEGIN TRANSACTION		/* トランザクション */	

/* WHERE句作成 */
SET @agstrWHERE_JIN = ' WHERE E_人員配置F.企業CD = ' + CONVERT(varchar,@KigyoCd) + 
				' AND E_人員配置F.年月日 >= + ' + '''' + @vcrTaisyobi_From  + '''' + 
				' AND E_人員配置F.年月日 <= + ' + '''' + @vcrTaisyobi_To  + ''''
SET @agstrWHERE_SIFT = ' WHERE E_ｼﾌﾄ申請F.企業CD = ' + CONVERT(varchar,@KigyoCd) + 
				' AND E_ｼﾌﾄ申請F.勤務区分 IN (0,1)' + 
				' AND E_ｼﾌﾄ申請F.年月日 >= + ' + '''' + @vcrTaisyobi_From  + '''' + 
				' AND E_ｼﾌﾄ申請F.年月日 <= + ' + '''' + @vcrTaisyobi_To  + ''''
IF @TempCd <> 0 
    BEGIN
	/* 他店舗へ応援の社員情報も表示 2002/04/16 by nakamoto ---s */

	SET @agstrWHERE_JIN = @agstrWHERE_JIN + 
				' AND (E_人員配置F.店舗CD = ' + CONVERT(varchar,@TempCd) +
				' OR (CASE WHEN M_社員.新店舗開始日 <= E_人員配置F.年月日 THEN M_社員.新店舗CD' +
				' ELSE M_社員.店舗CD END) = ' + CONVERT(varchar,@TempCd) + ') '

	/* 他店舗へ応援の社員情報も表示 2002/04/16 by nakamoto ---e */

	SET @agstrWHERE_SIFT = @agstrWHERE_SIFT + 
				' AND E_ｼﾌﾄ申請F.店舗CD = ' + CONVERT(varchar,@TempCd) 
    END
IF @SyainCd <> 0 
    BEGIN
	SET @agstrWHERE_JIN = @agstrWHERE_JIN + 
				' AND E_人員配置F.社員CD = ' + CONVERT(varchar,@SyainCd)
	SET @agstrWHERE_SIFT = @agstrWHERE_SIFT + 
				' AND E_ｼﾌﾄ申請F.社員CD = ' + CONVERT(varchar,@SyainCd)
    END
IF @SyainKbn = 0 
    BEGIN
	SET @agstrWHERE_JIN = @agstrWHERE_JIN + 
				' AND M_社員.社員区分 = ' + CONVERT(varchar,@SyainKbn)
	SET @agstrWHERE_SIFT = @agstrWHERE_SIFT + 
				' AND M_社員.社員区分 = ' + CONVERT(varchar,@SyainKbn)
    END
ELSE 
    BEGIN
	IF @SyainKbn <> 2 
            BEGIN
		SET @agstrWHERE_JIN = @agstrWHERE_JIN + ' AND M_社員.社員区分 <> 0'
		SET @agstrWHERE_SIFT = @agstrWHERE_SIFT + ' AND M_社員.社員区分 <> 0'
    	    END
    END
/*-----------------------*/
/*	主処理	 	 */
/*-----------------------*/
/*------------------------------------------------------------------------*/
/*    ①ﾜｰｸﾃｰﾌﾞﾙへE_人員配置F(出力元区分:1)の情報をInsert	  	  */
/*------------------------------------------------------------------------*/
/* 他店舗へ応援の社員情報も表示 2002/04/16 by nakamoto ---s */

SET @agstrQuery = 'INSERT INTO WE_従業員別ｼﾌﾄ表(' + 
			'SESSIONID,作成日時,店舗CD,店舗名称,配置店舗CD,配置店舗名称,配置部署CD,配置部署名称,社員CD,社員名称,社員区分,年月日' + 
			',出力元区分,勤務区分' + 
			',出勤時間,退勤時間,労働時間,人件費)' + 
			' SELECT ' + '''' + @SessionID + '''' + ',' + '''' + @SakuseiYMD + '''' + 
			',E_人員配置F.店舗CD,M_店舗.店舗名称' + 
			',A_M_店舗.店舗CD,A_M_店舗.店舗名称' + 
			',E_人員配置F.部署CD,M_部署.部署名称' + 
			',E_人員配置F.社員CD,M_社員.氏名,M_社員.社員区分,E_人員配置F.年月日' + 
			',1,E_人員配置F.勤務区分' + 
			',E_人員配置F.出勤時間,E_人員配置F.退勤時間' + 
			',E_人員配置F.労働時間,E_人員配置F.人件費' + 
		' FROM' + 
			' (E_人員配置F LEFT JOIN M_店舗 ON' + 
			' (E_人員配置F.企業CD = M_店舗.企業CD AND E_人員配置F.店舗CD = M_店舗.店舗CD))' +
			' LEFT JOIN M_社員 ON' +
			' (E_人員配置F.企業CD = M_社員.企業CD AND E_人員配置F.社員CD = M_社員.社員CD)' +
			' LEFT JOIN M_部署 ON' + 
			' (E_人員配置F.企業CD = M_部署.企業CD AND E_人員配置F.部署CD = M_部署.部署CD)' +
			' INNER JOIN M_店舗 as A_M_店舗 ON' + 
			' (M_社員.企業CD = A_M_店舗.企業CD)' + 
			' AND ' + 
			' ((CASE WHEN M_社員.新店舗開始日 <= E_人員配置F.年月日 THEN M_社員.新店舗CD ' + 
			' ELSE M_社員.店舗CD END) ' + 
			' = A_M_店舗.店舗CD) ' + 
			@agstrWHERE_JIN 

/* 他店舗へ応援の社員情報も表示 2002/04/16 by nakamoto ---e */

EXEC(@agstrQuery) 
IF @@error <> 0 GOTO Error_RollBack
/*------------------------------------------------------------------------*/
/*    ②ﾜｰｸﾃｰﾌﾞﾙへE_ｼﾌﾄ申請F(出力元区分:2)の情報をInsert 		  */
/*------------------------------------------------------------------------*/
SET @agstrQuery = 'INSERT INTO WE_従業員別ｼﾌﾄ表(' + 
			'SESSIONID,作成日時,店舗CD,店舗名称,社員CD,社員名称,社員区分,年月日' + 
			',出力元区分,勤務区分' + 
			',出勤時間,退勤時間,労働時間,人件費)' + 
		' SELECT ' + '''' + @SessionID + '''' + ',' + '''' + @SakuseiYMD + '''' + 
			',E_ｼﾌﾄ申請F.店舗CD,M_店舗.店舗名称' + 
			',E_ｼﾌﾄ申請F.社員CD,M_社員.氏名,M_社員.社員区分,E_ｼﾌﾄ申請F.年月日' + 
			',2,E_ｼﾌﾄ申請F.勤務区分' + 
			',E_ｼﾌﾄ申請F.出勤時間,E_ｼﾌﾄ申請F.退勤時間,0,0' + 
			' FROM' + 
			' (E_ｼﾌﾄ申請F LEFT JOIN M_店舗 ON' + 
			' (E_ｼﾌﾄ申請F.企業CD = M_店舗.企業CD AND E_ｼﾌﾄ申請F.店舗CD = M_店舗.店舗CD))' + 
			' LEFT JOIN M_社員 ON' +
			' (E_ｼﾌﾄ申請F.企業CD = M_社員.企業CD AND E_ｼﾌﾄ申請F.社員CD = M_社員.社員CD) ' +
		@agstrWHERE_SIFT
/*PRINT @agstrQuery*/
EXEC(@agstrQuery) 
IF @@error <> 0 GOTO Error_RollBack
/*------------------------------------------------------------------------*/
/*    ③ﾜｰｸﾃｰﾌﾞﾙ(店舗・社員・年月日でｸﾞﾙｰﾌﾟ化)を抽出	  	   	  */
/*	<ﾜｰｸﾃｰﾌﾞﾙに指定範囲の日付がない時>				  */
/*	(1)他店舗→空行Insert(出力元区分:0) 			  	  */
/*	(2)自店舗→他店で応援や休みを申請？	　			  */
/*	   ｼﾌﾄ申請Fに同年月・社員のﾚｺｰﾄﾞがあるかどうかﾁｪｯｸ		  */
/*	   ﾚｺｰﾄﾞ有り→空行Insert(出力元区分:0)	  			  */
/*	   ﾚｺｰﾄﾞ無し→自店舗で社員Mの勤務情報をInsert(出力元区分:3)	  */
/*------------------------------------------------------------------------*/
/* カーソル作成 */
DECLARE csrGrpWorkF CURSOR FOR
    SELECT WE_従業員別ｼﾌﾄ表.店舗CD,WE_従業員別ｼﾌﾄ表.社員CD,WE_従業員別ｼﾌﾄ表.年月日
	,M_店舗.店舗名称,M_社員.氏名,M_社員.社員区分
    FROM (WE_従業員別ｼﾌﾄ表 LEFT JOIN M_店舗 ON
	(M_店舗.企業CD = @KigyoCd
	AND WE_従業員別ｼﾌﾄ表.店舗CD = M_店舗.店舗CD)) LEFT JOIN M_社員 ON 
	(M_社員.企業CD = @KigyoCd
	AND WE_従業員別ｼﾌﾄ表.社員CD = M_社員.社員CD)
    WHERE WE_従業員別ｼﾌﾄ表.SESSIONID = @SessionID AND WE_従業員別ｼﾌﾄ表.作成日時 = @SakuseiYMD
    GROUP BY WE_従業員別ｼﾌﾄ表.店舗CD,WE_従業員別ｼﾌﾄ表.社員CD,WE_従業員別ｼﾌﾄ表.年月日
	,M_店舗.店舗名称,M_社員.氏名,M_社員.社員区分	
    ORDER BY WE_従業員別ｼﾌﾄ表.店舗CD,WE_従業員別ｼﾌﾄ表.社員CD,WE_従業員別ｼﾌﾄ表.年月日

/* カーソルOPEN */
OPEN csrGrpWorkF

/* レコードデータの読込 */
FETCH NEXT FROM csrGrpWorkF INTO
	@num_Tempcd,@num_Syaincd,@vcr_Ymd,@num_Tempnm,@num_Syainnm,@num_Syainkbn

/* 作成データありの時 */
IF @@FETCH_STATUS <> -1 
BEGIN

/* 変数に格納 */
SET @W_agnumTempcd = @num_Tempcd
SET @W_agnumSyaincd = @num_Syaincd
SET @W_agstrTempnm = @num_Tempnm
SET @W_agstrSyainnm = @num_Syainnm
SET @W_agnumSyainkbn = @num_Syainkbn
SET @W_agstrYmd	= @vcrTaisyobi_From

/*-----------------------------------------------*/
/* From_日付～ｶﾚﾝﾄﾚｺｰﾄﾞの前日迄のﾚｺｰﾄﾞを作成する */
/*-----------------------------------------------*/
WHILE @W_agstrYmd < @vcr_Ymd
    BEGIN
	/*自店舗CD取得*/
	SET @W_agnumJTempcd = dbo.fn_JiTempcd(@KigyoCd,@W_agnumSyaincd,@W_agstrYmd)
	/*他店舗で申請・人員配置された社員 → 空行Insert(出力元区分:0)*/
	IF @W_agnumTempcd <> @W_agnumJTempcd
	    BEGIN 
		INSERT INTO WE_従業員別ｼﾌﾄ表(
			SESSIONID,作成日時,店舗CD,店舗名称,社員CD,社員名称,社員区分,年月日
			,出力元区分,勤務区分,出勤時間,退勤時間,労働時間,人件費)
		VALUES(
			@SessionID,@SakuseiYMD,@W_agnumTempcd,@W_agstrTempnm
			,@W_agnumSyaincd,@W_agstrSyainnm,@W_agnumSyainkbn,@W_agstrYmd
			,0,0,'99:99','99:99',0,0)
	    END 
	ELSE
	    BEGIN
		/*自店舗→他店で応援や休みを申請？(ｼﾌﾄ申請Fから同社員ﾚｺｰﾄﾞ抽出)*/
		SET @numChkCd = Null
		SELECT  @numChkCd = 社員CD FROM E_ｼﾌﾄ申請F
			WHERE 企業CD = @KigyoCd	AND 社員CD = @W_agnumSyaincd AND 年月日 = @W_agstrYmd
			GROUP BY 企業CD,社員CD,年月日
		/*ﾚｺｰﾄﾞ有り(他店で応援や休みを申請している場合)→空行作成(出力元区分:0)*/
		IF @numChkCd IS NOT Null 
		    BEGIN
			INSERT INTO WE_従業員別ｼﾌﾄ表(
				SESSIONID,作成日時,店舗CD,店舗名称,社員CD,社員名称,社員区分,年月日
				,出力元区分,勤務区分,出勤時間,退勤時間,労働時間,人件費)
			VALUES(
				@SessionID,@SakuseiYMD,@W_agnumTempcd,@W_agstrTempnm
				,@W_agnumSyaincd,@W_agstrSyainnm,@W_agnumSyainkbn,@W_agstrYmd
				,0,0,'99:99','99:99',0,0)
		    END 
		/*ﾚｺｰﾄﾞ無し→自店舗で社員Mの勤務情報を作成(出力元区分:3)*/
		ELSE
		    BEGIN
			/* カーソル作成 */
			DECLARE csrSyainM CURSOR FOR
			SELECT @W_agstrYmd AS 祝祭日,曜日F.曜日
				,M_店舗.店舗名称 AS 自店舗名称
				,M_社員.氏名,M_社員.社員区分
				,M_社員.出勤時間開始0,M_社員.出勤時間終了0
				,M_社員.出勤時間開始1,M_社員.出勤時間終了1
				,M_社員.出勤時間開始2,M_社員.出勤時間終了2
				,M_社員.出勤時間開始3,M_社員.出勤時間終了3
				,M_社員.出勤時間開始4,M_社員.出勤時間終了4
				,M_社員.出勤時間開始5,M_社員.出勤時間終了5
				,M_社員.出勤時間開始6,M_社員.出勤時間終了6
				,M_社員.出勤時間開始7,M_社員.出勤時間終了7
			FROM M_社員,M_店舗
				,(SELECT MAX(曜日) AS 曜日 
					FROM (SELECT DATEPART(w,@W_agstrYmd) 曜日
						UNION SELECT 8 曜日 FROM M_祝祭日
						WHERE 年月日 = @W_agstrYmd) 曜日F
				) 曜日F 
			WHERE M_社員.企業CD = @KigyoCd AND M_社員.社員CD = @W_agnumSyaincd 
				AND M_店舗.企業CD = @KigyoCd AND M_店舗.店舗CD = @W_agnumJTempcd 
			/* カーソルOPEN */
			OPEN csrSyainM
			/* レコードデータの読込 */
			FETCH NEXT FROM csrSyainM INTO
				@vcr_HYmd,@vcr_Youbi,@num_JTempnm
				,@W_agstrSyainnm,@W_agnumSyainkbn
				,@vcr_TimeStr0,@vcr_TimeEnd0
				,@vcr_TimeStr1,@vcr_TimeEnd1
				,@vcr_TimeStr2,@vcr_TimeEnd2
				,@vcr_TimeStr3,@vcr_TimeEnd3
				,@vcr_TimeStr4,@vcr_TimeEnd4
				,@vcr_TimeStr5,@vcr_TimeEnd5
				,@vcr_TimeStr6,@vcr_TimeEnd6
				,@vcr_TimeStr7,@vcr_TimeEnd7
			/* 祝祭日の時(M_祝祭日にﾚｺｰﾄﾞが存在する時)  */
			IF @vcr_Youbi = 8
			    BEGIN
				SET @W_agstrStr = @vcr_TimeStr7
				SET @W_agstrEnd = @vcr_TimeEnd7
			    END
			/* 祝祭日以外の時 */
			ELSE IF @vcr_Youbi = 1
			    BEGIN
				/* 日曜日 */
				SET @W_agstrStr = @vcr_TimeStr0
				SET @W_agstrEnd = @vcr_TimeEnd0
			    END
			/* 月曜日 */
			ELSE IF @vcr_Youbi = 2
			    BEGIN
				SET @W_agstrStr = @vcr_TimeStr1
				SET @W_agstrEnd = @vcr_TimeEnd1
			    END
			/* 火曜日 */
			ELSE IF @vcr_Youbi = 3
			    BEGIN
				SET @W_agstrStr = @vcr_TimeStr2
				SET @W_agstrEnd = @vcr_TimeEnd2
			    END
			/* 水曜日 */
			ELSE IF @vcr_Youbi = 4
			   BEGIN
				SET @W_agstrStr = @vcr_TimeStr3
				SET @W_agstrEnd = @vcr_TimeEnd3
		    	    END
			/* 木曜日 */
			ELSE IF @vcr_Youbi = 5
			    BEGIN
			 	SET @W_agstrStr = @vcr_TimeStr4
				SET @W_agstrEnd = @vcr_TimeEnd4
			    END
			/* 金曜日 */
			ELSE IF @vcr_Youbi = 6
			    BEGIN
				SET @W_agstrStr = @vcr_TimeStr5
				SET @W_agstrEnd = @vcr_TimeEnd5
			    END
			/* 土曜日 */
			ELSE IF @vcr_Youbi = 7
			    BEGIN
				SET @W_agstrStr = @vcr_TimeStr6
				SET @W_agstrEnd = @vcr_TimeEnd6
			    END
			/*出勤以外の時*/
			IF @W_agstrStr IS NULL OR @W_agstrStr = '' OR @W_agstrEnd IS NULL OR @W_agstrEnd = ''
			    BEGIN
				SET @W_agstrStr = '99:99'
				SET @W_agstrEnd = '99:99'
			    END
			/*社員M情報をﾜｰｸに登録*/
			INSERT INTO WE_従業員別ｼﾌﾄ表(
				SESSIONID,作成日時,店舗CD,店舗名称,社員CD,社員名称,社員区分,年月日
				,出力元区分,勤務区分,出勤時間,退勤時間,労働時間,人件費)
			VALUES(
				@SessionID,@SakuseiYMD,@W_agnumJTempcd,@num_JTempnm
				,@W_agnumSyaincd,@W_agstrSyainnm,@W_agnumSyainkbn,@W_agstrYmd
				,3,0,@W_agstrStr,@W_agstrEnd,0,0)
			/* カーソルCLOSE */
			Close csrSyainM
			/* カーソル削除 */
			DEALLOCATE csrSyainM
		    END
	    END
	/* ﾚｺｰﾄﾞ+ 1 日を求める*/
	SET @W_agstrYmd = CONVERT(VARCHAR,DATEADD(Day,1,@W_agstrYmd), 111)
	
    END

/* 件数分繰り返す */
WHILE @@FETCH_STATUS <> -1
    BEGIN
	/* 店舗CD or 社員CDﾌﾞﾚｲｸ時 */
	IF @W_agnumTempcd <> @num_Tempcd or @W_agnumSyaincd <> @num_Syaincd
	    BEGIN
		/*-------------------------------------------*/
		/* 前ﾚｺｰﾄﾞの翌日～To_日付迄のﾚｺｰﾄﾞを作成する */
		/*-------------------------------------------*/
		WHILE @W_agstrYmd < @vcrTaisyobi_To
		    BEGIN
			/* 前ﾚｺｰﾄﾞ+ 1 日を求める*/
			SET @W_agstrYmd = CONVERT(VARCHAR,DATEADD(Day,1,@W_agstrYmd), 111)
			/*自店舗CD取得*/
			SET @W_agnumJTempcd = dbo.fn_JiTempcd(@KigyoCd,@W_agnumSyaincd,@W_agstrYmd)
			/*他店舗で申請・人員配置された社員 → 空行Insert(出力元区分:0)*/
			IF @W_agnumTempcd <> @W_agnumJTempcd
			    BEGIN
				INSERT INTO WE_従業員別ｼﾌﾄ表(
					SESSIONID,作成日時,店舗CD,店舗名称,社員CD,社員名称,社員区分,年月日
					,出力元区分,勤務区分,出勤時間,退勤時間,労働時間,人件費)
				VALUES(
					@SessionID,@SakuseiYMD,@W_agnumTempcd,@W_agstrTempnm
					,@W_agnumSyaincd,@W_agstrSyainnm,@W_agnumSyainkbn,@W_agstrYmd
					,0,0,'99:99','99:99',0,0)
			    END 
			ELSE
	    		    BEGIN
				/*自店舗→他店で応援や休みを申請？(ｼﾌﾄ申請Fから同社員ﾚｺｰﾄﾞ抽出)*/
				SET @numChkCd = Null
				SELECT  @numChkCd = 社員CD FROM E_ｼﾌﾄ申請F
					WHERE 企業CD = @KigyoCd	AND 社員CD = @W_agnumSyaincd AND 年月日 = @W_agstrYmd
					GROUP BY 企業CD,社員CD,年月日
				/*ﾚｺｰﾄﾞ有り(他店で応援や休みを申請している場合)→空行作成(出力元区分:0)*/
				IF @numChkCd IS NOT Null 
				    BEGIN
					INSERT INTO WE_従業員別ｼﾌﾄ表(
						SESSIONID,作成日時,店舗CD,店舗名称,社員CD,社員名称,社員区分,年月日
						,出力元区分,勤務区分,出勤時間,退勤時間,労働時間,人件費)
					VALUES(
						@SessionID,@SakuseiYMD,@W_agnumTempcd,@W_agstrTempnm
						,@W_agnumSyaincd,@W_agstrSyainnm,@W_agnumSyainkbn,@W_agstrYmd
						,0,0,'99:99','99:99',0,0)
				    END 
				/*ﾚｺｰﾄﾞ無し→自店舗で社員Mの勤務情報を作成(出力元区分:3)*/
				ELSE
				    BEGIN
					/* カーソル作成 */
					DECLARE csrSyainM CURSOR FOR
					SELECT @W_agstrYmd AS 祝祭日,曜日F.曜日
						,M_店舗.店舗名称 AS 自店舗名称
						,M_社員.氏名,M_社員.社員区分
						,M_社員.出勤時間開始0,M_社員.出勤時間終了0
						,M_社員.出勤時間開始1,M_社員.出勤時間終了1
						,M_社員.出勤時間開始2,M_社員.出勤時間終了2
						,M_社員.出勤時間開始3,M_社員.出勤時間終了3
						,M_社員.出勤時間開始4,M_社員.出勤時間終了4
						,M_社員.出勤時間開始5,M_社員.出勤時間終了5
						,M_社員.出勤時間開始6,M_社員.出勤時間終了6
						,M_社員.出勤時間開始7,M_社員.出勤時間終了7
					FROM M_社員,M_店舗
						,(SELECT MAX(曜日) AS 曜日 
							FROM (SELECT DATEPART(w,@W_agstrYmd) 曜日
								UNION SELECT 8 曜日 FROM M_祝祭日
								WHERE 年月日 = @W_agstrYmd) 曜日F
						) 曜日F 
					WHERE M_社員.企業CD = @KigyoCd AND M_社員.社員CD = @W_agnumSyaincd 
						AND M_店舗.企業CD = @KigyoCd AND M_店舗.店舗CD = @W_agnumJTempcd 
					/* カーソルOPEN */
					OPEN csrSyainM
					/* レコードデータの読込 */
					FETCH NEXT FROM csrSyainM INTO
						@vcr_HYmd,@vcr_Youbi,@num_JTempnm
						,@W_agstrSyainnm,@W_agnumSyainkbn
						,@vcr_TimeStr0,@vcr_TimeEnd0
						,@vcr_TimeStr1,@vcr_TimeEnd1
						,@vcr_TimeStr2,@vcr_TimeEnd2
						,@vcr_TimeStr3,@vcr_TimeEnd3
						,@vcr_TimeStr4,@vcr_TimeEnd4
						,@vcr_TimeStr5,@vcr_TimeEnd5
						,@vcr_TimeStr6,@vcr_TimeEnd6
						,@vcr_TimeStr7,@vcr_TimeEnd7
					/* 祝祭日の時(M_祝祭日にﾚｺｰﾄﾞが存在する時)  */
					IF @vcr_Youbi = 8
					    BEGIN
						SET @W_agstrStr = @vcr_TimeStr7
						SET @W_agstrEnd = @vcr_TimeEnd7
					    END
					/* 祝祭日以外の時 */
					ELSE IF @vcr_Youbi = 1
					    BEGIN
						/* 日曜日 */
						SET @W_agstrStr = @vcr_TimeStr0
						SET @W_agstrEnd = @vcr_TimeEnd0
					    END
					/* 月曜日 */
					ELSE IF @vcr_Youbi = 2
					    BEGIN
						SET @W_agstrStr = @vcr_TimeStr1
						SET @W_agstrEnd = @vcr_TimeEnd1
					    END
					/* 火曜日 */
					ELSE IF @vcr_Youbi = 3
					    BEGIN
						SET @W_agstrStr = @vcr_TimeStr2
						SET @W_agstrEnd = @vcr_TimeEnd2
					    END
					/* 水曜日 */
					ELSE IF @vcr_Youbi = 4
					   BEGIN
						SET @W_agstrStr = @vcr_TimeStr3
						SET @W_agstrEnd = @vcr_TimeEnd3
				    	    END
					/* 木曜日 */
					ELSE IF @vcr_Youbi = 5
					    BEGIN
					 	SET @W_agstrStr = @vcr_TimeStr4
						SET @W_agstrEnd = @vcr_TimeEnd4
					    END
					/* 金曜日 */
					ELSE IF @vcr_Youbi = 6
					    BEGIN
						SET @W_agstrStr = @vcr_TimeStr5
						SET @W_agstrEnd = @vcr_TimeEnd5
					    END
					/* 土曜日 */
					ELSE IF @vcr_Youbi = 7
					    BEGIN
						SET @W_agstrStr = @vcr_TimeStr6
						SET @W_agstrEnd = @vcr_TimeEnd6
					    END
					/*出勤以外の時*/
					IF @W_agstrStr IS NULL OR @W_agstrStr = '' OR 
						@W_agstrEnd IS NULL OR @W_agstrEnd = ''
					    BEGIN
						SET @W_agstrStr = '99:99'
						SET @W_agstrEnd = '99:99'
					    END
					/*社員M情報をﾜｰｸに登録*/
					INSERT INTO WE_従業員別ｼﾌﾄ表(
						SESSIONID,作成日時,店舗CD,店舗名称,社員CD,社員名称,社員区分,年月日
						,出力元区分,勤務区分,出勤時間,退勤時間,労働時間,人件費)
					VALUES(
						@SessionID,@SakuseiYMD,@W_agnumJTempcd,@num_JTempnm
						,@W_agnumSyaincd,@W_agstrSyainnm,@W_agnumSyainkbn,@W_agstrYmd
						,3,0,@W_agstrStr,@W_agstrEnd,0,0)
					/* カーソルCLOSE */
					Close csrSyainM
					/* カーソル削除 */
					DEALLOCATE csrSyainM
				    END
			    END
		    END
		
		/* 変数に格納 */
		SET @W_agnumTempcd = @num_Tempcd
		SET @W_agnumSyaincd = @num_Syaincd
		SET @W_agstrTempnm = @num_Tempnm
		SET @W_agstrSyainnm = @num_Syainnm
		SET @W_agnumSyainkbn = @num_Syainkbn
		SET @W_agstrYmd	= @vcrTaisyobi_From

		/*-----------------------------------------------*/
		/* From_日付～ｶﾚﾝﾄﾚｺｰﾄﾞの前日迄のﾚｺｰﾄﾞを作成する */
		/*-----------------------------------------------*/
		WHILE @W_agstrYmd < @vcr_Ymd
		    BEGIN
			/*自店舗CD取得*/
			SET @W_agnumJTempcd = dbo.fn_JiTempcd(@KigyoCd,@W_agnumSyaincd,@W_agstrYmd)
			/*他店舗で申請・人員配置された社員 → 空行Insert(出力元区分:0)*/
			IF @W_agnumTempcd <> @W_agnumJTempcd
			    BEGIN
				INSERT INTO WE_従業員別ｼﾌﾄ表(
					SESSIONID,作成日時,店舗CD,店舗名称,社員CD,社員名称,社員区分,年月日
					,出力元区分,勤務区分,出勤時間,退勤時間,労働時間,人件費)
				VALUES(
					@SessionID,@SakuseiYMD,@W_agnumTempcd,@W_agstrTempnm
					,@W_agnumSyaincd,@W_agstrSyainnm,@W_agnumSyainkbn,@W_agstrYmd
					,0,0,'99:99','99:99',0,0)
			    END 
			ELSE
			    BEGIN
				/*自店舗→他店で応援や休みを申請？(ｼﾌﾄ申請Fから同社員ﾚｺｰﾄﾞ抽出)*/
				SET @numChkCd = Null
				SELECT  @numChkCd = 社員CD FROM E_ｼﾌﾄ申請F
					WHERE 企業CD = @KigyoCd	AND 社員CD = @W_agnumSyaincd AND 年月日 = @W_agstrYmd
					GROUP BY 企業CD,社員CD,年月日
				/*ﾚｺｰﾄﾞ有り(他店で応援や休みを申請している場合)→空行作成(出力元区分:0)*/
				IF @numChkCd IS NOT Null 
				    BEGIN
					INSERT INTO WE_従業員別ｼﾌﾄ表(
						SESSIONID,作成日時,店舗CD,店舗名称,社員CD,社員名称,社員区分,年月日
						,出力元区分,勤務区分,出勤時間,退勤時間,労働時間,人件費)
					VALUES(
						@SessionID,@SakuseiYMD,@W_agnumTempcd,@W_agstrTempnm
						,@W_agnumSyaincd,@W_agstrSyainnm,@W_agnumSyainkbn,@W_agstrYmd
						,0,0,'99:99','99:99',0,0)
				    END 
				/*ﾚｺｰﾄﾞ無し→自店舗で社員Mの勤務情報を作成(出力元区分:3)*/
				ELSE
				    BEGIN
					/* カーソル作成 */
					DECLARE csrSyainM CURSOR FOR
					SELECT @W_agstrYmd AS 祝祭日,曜日F.曜日
						,M_店舗.店舗名称 AS 自店舗名称
						,M_社員.氏名,M_社員.社員区分
						,M_社員.出勤時間開始0,M_社員.出勤時間終了0
						,M_社員.出勤時間開始1,M_社員.出勤時間終了1
						,M_社員.出勤時間開始2,M_社員.出勤時間終了2
						,M_社員.出勤時間開始3,M_社員.出勤時間終了3
						,M_社員.出勤時間開始4,M_社員.出勤時間終了4
						,M_社員.出勤時間開始5,M_社員.出勤時間終了5
						,M_社員.出勤時間開始6,M_社員.出勤時間終了6
						,M_社員.出勤時間開始7,M_社員.出勤時間終了7
					FROM M_社員,M_店舗
						,(SELECT MAX(曜日) AS 曜日 
							FROM (SELECT DATEPART(w,@W_agstrYmd) 曜日
								UNION SELECT 8 曜日 FROM M_祝祭日
								WHERE 年月日 = @W_agstrYmd) 曜日F
						) 曜日F 
					WHERE M_社員.企業CD = @KigyoCd AND M_社員.社員CD = @W_agnumSyaincd 
						AND M_店舗.企業CD = @KigyoCd AND M_店舗.店舗CD = @W_agnumJTempcd 
					/* カーソルOPEN */
					OPEN csrSyainM
					/* レコードデータの読込 */
					FETCH NEXT FROM csrSyainM INTO
						@vcr_HYmd,@vcr_Youbi,@num_JTempnm
						,@W_agstrSyainnm,@W_agnumSyainkbn
						,@vcr_TimeStr0,@vcr_TimeEnd0
						,@vcr_TimeStr1,@vcr_TimeEnd1
						,@vcr_TimeStr2,@vcr_TimeEnd2
						,@vcr_TimeStr3,@vcr_TimeEnd3
						,@vcr_TimeStr4,@vcr_TimeEnd4
						,@vcr_TimeStr5,@vcr_TimeEnd5
						,@vcr_TimeStr6,@vcr_TimeEnd6
						,@vcr_TimeStr7,@vcr_TimeEnd7
					/* 祝祭日の時(M_祝祭日にﾚｺｰﾄﾞが存在する時)  */
					IF @vcr_Youbi = 8
					    BEGIN
						SET @W_agstrStr = @vcr_TimeStr7
						SET @W_agstrEnd = @vcr_TimeEnd7
					    END
					/* 祝祭日以外の時 */
					ELSE IF @vcr_Youbi = 1
					    BEGIN
						/* 日曜日 */
						SET @W_agstrStr = @vcr_TimeStr0
						SET @W_agstrEnd = @vcr_TimeEnd0
					    END
					/* 月曜日 */
					ELSE IF @vcr_Youbi = 2
					    BEGIN
						SET @W_agstrStr = @vcr_TimeStr1
						SET @W_agstrEnd = @vcr_TimeEnd1
					    END
					/* 火曜日 */
					ELSE IF @vcr_Youbi = 3
					    BEGIN
						SET @W_agstrStr = @vcr_TimeStr2
						SET @W_agstrEnd = @vcr_TimeEnd2
					    END
					/* 水曜日 */
					ELSE IF @vcr_Youbi = 4
					   BEGIN
						SET @W_agstrStr = @vcr_TimeStr3
						SET @W_agstrEnd = @vcr_TimeEnd3
				    	    END
					/* 木曜日 */
					ELSE IF @vcr_Youbi = 5
					    BEGIN
					 	SET @W_agstrStr = @vcr_TimeStr4
						SET @W_agstrEnd = @vcr_TimeEnd4
					    END
					/* 金曜日 */
					ELSE IF @vcr_Youbi = 6
					    BEGIN
						SET @W_agstrStr = @vcr_TimeStr5
						SET @W_agstrEnd = @vcr_TimeEnd5
					    END
					/* 土曜日 */
					ELSE IF @vcr_Youbi = 7
					    BEGIN
						SET @W_agstrStr = @vcr_TimeStr6
						SET @W_agstrEnd = @vcr_TimeEnd6
					    END
					/*出勤以外の時*/
					IF @W_agstrStr IS NULL OR @W_agstrStr = '' 
						OR @W_agstrEnd IS NULL OR @W_agstrEnd = ''
					    BEGIN
						SET @W_agstrStr = '99:99'
						SET @W_agstrEnd = '99:99'
					    END
					/*社員M情報をﾜｰｸに登録*/
					INSERT INTO WE_従業員別ｼﾌﾄ表(
						SESSIONID,作成日時,店舗CD,店舗名称,社員CD,社員名称,社員区分,年月日
						,出力元区分,勤務区分,出勤時間,退勤時間,労働時間,人件費)
					VALUES(
						@SessionID,@SakuseiYMD,@W_agnumJTempcd,@num_JTempnm
						,@W_agnumSyaincd,@W_agstrSyainnm,@W_agnumSyainkbn,@W_agstrYmd
						,3,0,@W_agstrStr,@W_agstrEnd,0,0)
					/* カーソルCLOSE */
					Close csrSyainM
					/* カーソル削除 */
					DEALLOCATE csrSyainM
				    END
			    END
			/* ﾚｺｰﾄﾞ+ 1 日を求める*/
			SET @W_agstrYmd = CONVERT(VARCHAR,DATEADD(Day,1,@W_agstrYmd), 111)
	        END 
	    END
	ELSE
	    BEGIN
		/*---------------------------------------------------*/
		/* 前ﾚｺｰﾄﾞの翌日～ｶﾚﾝﾄﾚｺｰﾄﾞの前日迄のﾚｺｰﾄﾞを作成する */
		/* (抜けている日付のﾚｺｰﾄﾞ) 			     */
		/*---------------------------------------------------*/
		WHILE CONVERT(VARCHAR,DATEADD(Day,1,@W_agstrYmd), 111) < @vcr_Ymd  
		    BEGIN
			/* ﾚｺｰﾄﾞ+ 1 日を求める*/
			SET @W_agstrYmd = CONVERT(VARCHAR,DATEADD(Day,1,@W_agstrYmd), 111)
			/*自店舗CD取得*/
			SET @W_agnumJTempcd = dbo.fn_JiTempcd(@KigyoCd,@W_agnumSyaincd,@W_agstrYmd)
			/*他店舗で申請・人員配置された社員 → 空行Insert(出力元区分:0)*/
			IF @W_agnumTempcd <> @W_agnumJTempcd
			    BEGIN
				INSERT INTO WE_従業員別ｼﾌﾄ表(
					SESSIONID,作成日時,店舗CD,店舗名称,社員CD,社員名称,社員区分,年月日
					,出力元区分,勤務区分,出勤時間,退勤時間,労働時間,人件費)
				VALUES(
					@SessionID,@SakuseiYMD,@W_agnumTempcd,@W_agstrTempnm
					,@W_agnumSyaincd,@W_agstrSyainnm,@W_agnumSyainkbn,@W_agstrYmd
					,0,0,'99:99','99:99',0,0)
			    END 
			ELSE
			    BEGIN
				/*自店舗→他店で応援や休みを申請？(ｼﾌﾄ申請Fから同社員ﾚｺｰﾄﾞ抽出)*/
				SET @numChkCd = Null
				SELECT  @numChkCd = 社員CD FROM E_ｼﾌﾄ申請F
					WHERE 企業CD = @KigyoCd	AND 社員CD = @W_agnumSyaincd AND 年月日 = @W_agstrYmd
					GROUP BY 企業CD,社員CD,年月日
				/*ﾚｺｰﾄﾞ有り(他店で応援や休みを申請している場合)→空行作成(出力元区分:0)*/
				IF @numChkCd IS NOT Null 
				    BEGIN
					INSERT INTO WE_従業員別ｼﾌﾄ表(
						SESSIONID,作成日時,店舗CD,店舗名称,社員CD,社員名称,社員区分,年月日
						,出力元区分,勤務区分,出勤時間,退勤時間,労働時間,人件費)
					VALUES(
						@SessionID,@SakuseiYMD,@W_agnumTempcd,@W_agstrTempnm
						,@W_agnumSyaincd,@W_agstrSyainnm,@W_agnumSyainkbn,@W_agstrYmd
						,0,0,'99:99','99:99',0,0)
				    END 
				/*ﾚｺｰﾄﾞ無し→自店舗で社員Mの勤務情報を作成(出力元区分:3)*/
				ELSE
				    BEGIN
					/* カーソル作成 */
					DECLARE csrSyainM CURSOR FOR
					SELECT @W_agstrYmd AS 祝祭日,曜日F.曜日
						,M_店舗.店舗名称 AS 自店舗名称
						,M_社員.氏名,M_社員.社員区分
						,M_社員.出勤時間開始0,M_社員.出勤時間終了0
						,M_社員.出勤時間開始1,M_社員.出勤時間終了1
						,M_社員.出勤時間開始2,M_社員.出勤時間終了2
						,M_社員.出勤時間開始3,M_社員.出勤時間終了3
						,M_社員.出勤時間開始4,M_社員.出勤時間終了4
						,M_社員.出勤時間開始5,M_社員.出勤時間終了5
						,M_社員.出勤時間開始6,M_社員.出勤時間終了6
						,M_社員.出勤時間開始7,M_社員.出勤時間終了7
					FROM M_社員,M_店舗
						,(SELECT MAX(曜日) AS 曜日 
							FROM (SELECT DATEPART(w,@W_agstrYmd) 曜日
								UNION SELECT 8 曜日 FROM M_祝祭日
								WHERE 年月日 = @W_agstrYmd) 曜日F
						) 曜日F 
					WHERE M_社員.企業CD = @KigyoCd AND M_社員.社員CD = @W_agnumSyaincd 
						AND M_店舗.企業CD = @KigyoCd AND M_店舗.店舗CD = @W_agnumJTempcd 
					/* カーソルOPEN */
					OPEN csrSyainM
					/* レコードデータの読込 */
					FETCH NEXT FROM csrSyainM INTO
						@vcr_HYmd,@vcr_Youbi,@num_JTempnm
						,@W_agstrSyainnm,@W_agnumSyainkbn
						,@vcr_TimeStr0,@vcr_TimeEnd0
						,@vcr_TimeStr1,@vcr_TimeEnd1
						,@vcr_TimeStr2,@vcr_TimeEnd2
						,@vcr_TimeStr3,@vcr_TimeEnd3
						,@vcr_TimeStr4,@vcr_TimeEnd4
						,@vcr_TimeStr5,@vcr_TimeEnd5
						,@vcr_TimeStr6,@vcr_TimeEnd6
						,@vcr_TimeStr7,@vcr_TimeEnd7
					/* 祝祭日の時(M_祝祭日にﾚｺｰﾄﾞが存在する時)  */
					IF @vcr_Youbi = 8
					    BEGIN
						SET @W_agstrStr = @vcr_TimeStr7
						SET @W_agstrEnd = @vcr_TimeEnd7
					    END
					/* 祝祭日以外の時 */
					ELSE IF @vcr_Youbi = 1
					    BEGIN
						/* 日曜日 */
						SET @W_agstrStr = @vcr_TimeStr0
						SET @W_agstrEnd = @vcr_TimeEnd0
					    END
					/* 月曜日 */
					ELSE IF @vcr_Youbi = 2
					    BEGIN
						SET @W_agstrStr = @vcr_TimeStr1
						SET @W_agstrEnd = @vcr_TimeEnd1
					    END
					/* 火曜日 */
					ELSE IF @vcr_Youbi = 3
					    BEGIN
						SET @W_agstrStr = @vcr_TimeStr2
						SET @W_agstrEnd = @vcr_TimeEnd2
					    END
					/* 水曜日 */
					ELSE IF @vcr_Youbi = 4
					   BEGIN
						SET @W_agstrStr = @vcr_TimeStr3
						SET @W_agstrEnd = @vcr_TimeEnd3
				    	    END
					/* 木曜日 */
					ELSE IF @vcr_Youbi = 5
					    BEGIN
					 	SET @W_agstrStr = @vcr_TimeStr4
						SET @W_agstrEnd = @vcr_TimeEnd4
					    END
					/* 金曜日 */
					ELSE IF @vcr_Youbi = 6
					    BEGIN
						SET @W_agstrStr = @vcr_TimeStr5
						SET @W_agstrEnd = @vcr_TimeEnd5
					    END
					/* 土曜日 */
					ELSE IF @vcr_Youbi = 7
					    BEGIN
						SET @W_agstrStr = @vcr_TimeStr6
						SET @W_agstrEnd = @vcr_TimeEnd6
					    END
					/*出勤以外の時*/
					IF @W_agstrStr IS NULL OR @W_agstrStr = '' 
						OR @W_agstrEnd IS NULL OR @W_agstrEnd = ''
					    BEGIN
						SET @W_agstrStr = '99:99'
						SET @W_agstrEnd = '99:99'
					    END
					/*社員M情報をﾜｰｸに登録*/
					INSERT INTO WE_従業員別ｼﾌﾄ表(
						SESSIONID,作成日時,店舗CD,店舗名称,社員CD,社員名称,社員区分,年月日
						,出力元区分,勤務区分,出勤時間,退勤時間,労働時間,人件費)
					VALUES(
						@SessionID,@SakuseiYMD,@W_agnumJTempcd,@num_JTempnm
						,@W_agnumSyaincd,@W_agstrSyainnm,@W_agnumSyainkbn,@W_agstrYmd
						,3,0,@W_agstrStr,@W_agstrEnd,0,0)
					/* カーソルCLOSE */
					Close csrSyainM
					/* カーソル削除 */
					DEALLOCATE csrSyainM
				   END
			    END
		    END 
	    END
	/*前ﾚｺｰﾄﾞ日付格納*/
	SET @W_agstrYmd = @vcr_Ymd
	/* レコードデータの読込 */
	FETCH NEXT FROM csrGrpWorkF INTO
		@num_Tempcd,@num_Syaincd,@vcr_Ymd,@num_Tempnm,@num_Syainnm,@num_Syainkbn
    END
/* 最終ﾚｺｰﾄﾞ */
/*-------------------------------------------*/
/* 前ﾚｺｰﾄﾞの翌日～To_日付迄のﾚｺｰﾄﾞを作成する */
/*-------------------------------------------*/
WHILE @W_agstrYmd < @vcrTaisyobi_To
    BEGIN
	/* 前ﾚｺｰﾄﾞ+ 1 日を求める*/
	SET @W_agstrYmd = CONVERT(VARCHAR,DATEADD(Day,1,@W_agstrYmd), 111)
	/*自店舗CD取得*/
	SET @W_agnumJTempcd = dbo.fn_JiTempcd(@KigyoCd,@W_agnumSyaincd,@W_agstrYmd)
	/*他店舗で申請・人員配置された社員 → 空行Insert(出力元区分:0)*/
	IF @W_agnumTempcd <> @W_agnumJTempcd
	    BEGIN
		INSERT INTO WE_従業員別ｼﾌﾄ表(
			SESSIONID,作成日時,店舗CD,店舗名称,社員CD,社員名称,社員区分,年月日
			,出力元区分,勤務区分,出勤時間,退勤時間,労働時間,人件費)
		VALUES(
			@SessionID,@SakuseiYMD,@W_agnumTempcd,@W_agstrTempnm
			,@W_agnumSyaincd,@W_agstrSyainnm,@W_agnumSyainkbn,@W_agstrYmd
			,0,0,'99:99','99:99',0,0)
	    END 
	ELSE
	    BEGIN
		/*自店舗→他店で応援や休みを申請？(ｼﾌﾄ申請Fから同社員ﾚｺｰﾄﾞ抽出)*/
		SET @numChkCd = Null
		SELECT  @numChkCd = 社員CD FROM E_ｼﾌﾄ申請F
			WHERE 企業CD = @KigyoCd	AND 社員CD = @W_agnumSyaincd AND 年月日 = @W_agstrYmd
			GROUP BY 企業CD,社員CD,年月日
		/*ﾚｺｰﾄﾞ有り(他店で応援や休みを申請している場合)→空行作成(出力元区分:0)*/
		IF @numChkCd IS NOT Null 
		    BEGIN
			INSERT INTO WE_従業員別ｼﾌﾄ表(
				SESSIONID,作成日時,店舗CD,店舗名称,社員CD,社員名称,社員区分,年月日
				,出力元区分,勤務区分,出勤時間,退勤時間,労働時間,人件費)
			VALUES(
				@SessionID,@SakuseiYMD,@W_agnumTempcd,@W_agstrTempnm
				,@W_agnumSyaincd,@W_agstrSyainnm,@W_agnumSyainkbn,@W_agstrYmd
				,0,0,'99:99','99:99',0,0)
		    END 
		/*ﾚｺｰﾄﾞ無し→自店舗で社員Mの勤務情報を作成(出力元区分:3)*/
		ELSE
		    BEGIN
			/* カーソル作成 */
			DECLARE csrSyainM CURSOR FOR
			SELECT @W_agstrYmd AS 祝祭日,曜日F.曜日
				,M_店舗.店舗名称 AS 自店舗名称
				,M_社員.氏名,M_社員.社員区分
				,M_社員.出勤時間開始0,M_社員.出勤時間終了0
				,M_社員.出勤時間開始1,M_社員.出勤時間終了1
				,M_社員.出勤時間開始2,M_社員.出勤時間終了2
				,M_社員.出勤時間開始3,M_社員.出勤時間終了3
				,M_社員.出勤時間開始4,M_社員.出勤時間終了4
				,M_社員.出勤時間開始5,M_社員.出勤時間終了5
				,M_社員.出勤時間開始6,M_社員.出勤時間終了6
				,M_社員.出勤時間開始7,M_社員.出勤時間終了7
			FROM M_社員,M_店舗
				,(SELECT MAX(曜日) AS 曜日 
					FROM (SELECT DATEPART(w,@W_agstrYmd) 曜日
						UNION SELECT 8 曜日 FROM M_祝祭日
						WHERE 年月日 = @W_agstrYmd) 曜日F
				) 曜日F 
			WHERE M_社員.企業CD = @KigyoCd AND M_社員.社員CD = @W_agnumSyaincd 
				AND M_店舗.企業CD = @KigyoCd AND M_店舗.店舗CD = @W_agnumJTempcd 
			/* カーソルOPEN */
			OPEN csrSyainM
			/* レコードデータの読込 */
			FETCH NEXT FROM csrSyainM INTO
				@vcr_HYmd,@vcr_Youbi,@num_JTempnm
				,@W_agstrSyainnm,@W_agnumSyainkbn
				,@vcr_TimeStr0,@vcr_TimeEnd0
				,@vcr_TimeStr1,@vcr_TimeEnd1
				,@vcr_TimeStr2,@vcr_TimeEnd2
				,@vcr_TimeStr3,@vcr_TimeEnd3
				,@vcr_TimeStr4,@vcr_TimeEnd4
				,@vcr_TimeStr5,@vcr_TimeEnd5
				,@vcr_TimeStr6,@vcr_TimeEnd6
				,@vcr_TimeStr7,@vcr_TimeEnd7
			/* 祝祭日の時(M_祝祭日にﾚｺｰﾄﾞが存在する時)  */
			IF @vcr_Youbi = 8
			    BEGIN
				SET @W_agstrStr = @vcr_TimeStr7
				SET @W_agstrEnd = @vcr_TimeEnd7
			    END
			/* 祝祭日以外の時 */
			ELSE IF @vcr_Youbi = 1
			    BEGIN
				/* 日曜日 */
				SET @W_agstrStr = @vcr_TimeStr0
				SET @W_agstrEnd = @vcr_TimeEnd0
			    END
			/* 月曜日 */
			ELSE IF @vcr_Youbi = 2
			    BEGIN
				SET @W_agstrStr = @vcr_TimeStr1
				SET @W_agstrEnd = @vcr_TimeEnd1
			    END
			/* 火曜日 */
			ELSE IF @vcr_Youbi = 3
			    BEGIN
				SET @W_agstrStr = @vcr_TimeStr2
				SET @W_agstrEnd = @vcr_TimeEnd2
			    END
			/* 水曜日 */
			ELSE IF @vcr_Youbi = 4
			   BEGIN
				SET @W_agstrStr = @vcr_TimeStr3
				SET @W_agstrEnd = @vcr_TimeEnd3
		    	    END
			/* 木曜日 */
			ELSE IF @vcr_Youbi = 5
			    BEGIN
			 	SET @W_agstrStr = @vcr_TimeStr4
				SET @W_agstrEnd = @vcr_TimeEnd4
			    END
			/* 金曜日 */
			ELSE IF @vcr_Youbi = 6
			    BEGIN
				SET @W_agstrStr = @vcr_TimeStr5
				SET @W_agstrEnd = @vcr_TimeEnd5
			    END
			/* 土曜日 */
			ELSE IF @vcr_Youbi = 7
			    BEGIN
				SET @W_agstrStr = @vcr_TimeStr6
				SET @W_agstrEnd = @vcr_TimeEnd6
			    END
			/*出勤以外の時*/
			IF @W_agstrStr IS NULL OR @W_agstrStr = '' OR @W_agstrEnd IS NULL OR @W_agstrEnd = ''
			    BEGIN
				SET @W_agstrStr = '99:99'
				SET @W_agstrEnd = '99:99'
			    END
			/*社員M情報をﾜｰｸに登録*/
			INSERT INTO WE_従業員別ｼﾌﾄ表(
				SESSIONID,作成日時,店舗CD,店舗名称,社員CD,社員名称,社員区分,年月日
				,出力元区分,勤務区分,出勤時間,退勤時間,労働時間,人件費)
			VALUES(
				@SessionID,@SakuseiYMD,@W_agnumJTempcd,@num_JTempnm
				,@W_agnumSyaincd,@W_agstrSyainnm,@W_agnumSyainkbn,@W_agstrYmd
				,3,0,@W_agstrStr,@W_agstrEnd,0,0)
			/* カーソルCLOSE */
			Close csrSyainM
			/* カーソル削除 */
			DEALLOCATE csrSyainM
		    END
	    END
    END
END
/* カーソルCLOSE */
Close csrGrpWorkF
/* カーソル削除 */
DEALLOCATE csrGrpWorkF
/*------------------------------------------------------------------------*/
/*    ④自店舗ﾃﾞｰﾀで出力元区分:1(人員配置F)のﾜｰｸﾃｰﾌﾞﾙを   		　*/
/*	店舗・社員・年月日でｸﾞﾙｰﾌﾟ化して抽出 				　*/
/*	ｼﾌﾄ申請Fに同年月・社員のﾚｺｰﾄﾞがあるかどうかﾁｪｯｸ		  	  */
/*	→ﾚｺｰﾄﾞ無し→自店舗で社員Mの勤務情報をInsert(出力元区分:3)        */
/*------------------------------------------------------------------------*/
/* カーソル作成 */
DECLARE csrGrpWorkF CURSOR FOR
    SELECT WE_従業員別ｼﾌﾄ表.店舗CD,WE_従業員別ｼﾌﾄ表.社員CD,WE_従業員別ｼﾌﾄ表.年月日
    FROM WE_従業員別ｼﾌﾄ表
    WHERE WE_従業員別ｼﾌﾄ表.SESSIONID = @SessionID AND WE_従業員別ｼﾌﾄ表.作成日時 = @SakuseiYMD
	AND WE_従業員別ｼﾌﾄ表.出力元区分 = 1
	AND WE_従業員別ｼﾌﾄ表.店舗CD = dbo.fn_JiTempcd(@KigyoCd,WE_従業員別ｼﾌﾄ表.社員CD,WE_従業員別ｼﾌﾄ表.年月日)
    GROUP BY WE_従業員別ｼﾌﾄ表.店舗CD,WE_従業員別ｼﾌﾄ表.社員CD,WE_従業員別ｼﾌﾄ表.年月日
	,WE_従業員別ｼﾌﾄ表.出力元区分
    ORDER BY WE_従業員別ｼﾌﾄ表.店舗CD,WE_従業員別ｼﾌﾄ表.社員CD,WE_従業員別ｼﾌﾄ表.年月日

/* カーソルOPEN */
OPEN csrGrpWorkF

/* レコードデータの読込 */
FETCH NEXT FROM csrGrpWorkF INTO
	@num_JTempcd,@num_Syaincd,@vcr_Ymd

/* 件数分繰り返す */
WHILE @@FETCH_STATUS <> -1
    BEGIN
	/*他店で応援や休みを申請？(ｼﾌﾄ申請Fから同社員ﾚｺｰﾄﾞ抽出)*/
	SET @numChkCd = Null
	SELECT  @numChkCd = 社員CD FROM E_ｼﾌﾄ申請F
		WHERE 企業CD = @KigyoCd	AND 社員CD = @num_Syaincd AND 年月日 = @vcr_Ymd
		GROUP BY 企業CD,社員CD,年月日
	/*ﾚｺｰﾄﾞ無し→自店舗で社員Mの勤務情報を作成(出力元区分:3)*/
	IF @numChkCd IS Null 
	    BEGIN
		/* カーソル作成 */
		DECLARE csrSyainM CURSOR FOR
		SELECT @W_agstrYmd AS 祝祭日,曜日F.曜日
			,M_店舗.店舗名称 AS 自店舗名称
			,M_社員.氏名,M_社員.社員区分
			,M_社員.出勤時間開始0,M_社員.出勤時間終了0
			,M_社員.出勤時間開始1,M_社員.出勤時間終了1
			,M_社員.出勤時間開始2,M_社員.出勤時間終了2
			,M_社員.出勤時間開始3,M_社員.出勤時間終了3
			,M_社員.出勤時間開始4,M_社員.出勤時間終了4
			,M_社員.出勤時間開始5,M_社員.出勤時間終了5
			,M_社員.出勤時間開始6,M_社員.出勤時間終了6
			,M_社員.出勤時間開始7,M_社員.出勤時間終了7
		FROM M_社員,M_店舗
			,(SELECT MAX(曜日) AS 曜日 
				FROM (SELECT DATEPART(w,@vcr_Ymd) 曜日
					UNION SELECT 8 曜日 FROM M_祝祭日
					WHERE 年月日 = @vcr_Ymd) 曜日F
			) 曜日F 
		WHERE M_社員.企業CD = @KigyoCd AND M_社員.社員CD = @num_Syaincd 
			AND M_店舗.企業CD = @KigyoCd AND M_店舗.店舗CD = @num_JTempcd 
		/* カーソルOPEN */
		OPEN csrSyainM
		/* レコードデータの読込 */
		FETCH NEXT FROM csrSyainM INTO
			@vcr_HYmd,@vcr_Youbi,@num_JTempnm
			,@num_Syainnm,@num_Syainkbn
			,@vcr_TimeStr0,@vcr_TimeEnd0
			,@vcr_TimeStr1,@vcr_TimeEnd1
			,@vcr_TimeStr2,@vcr_TimeEnd2
			,@vcr_TimeStr3,@vcr_TimeEnd3
			,@vcr_TimeStr4,@vcr_TimeEnd4
			,@vcr_TimeStr5,@vcr_TimeEnd5
			,@vcr_TimeStr6,@vcr_TimeEnd6
			,@vcr_TimeStr7,@vcr_TimeEnd7
		/* 祝祭日の時(M_祝祭日にﾚｺｰﾄﾞが存在する時)  */
		IF @vcr_Youbi = 8
		   BEGIN
			SET @W_agstrStr = @vcr_TimeStr7
			SET @W_agstrEnd = @vcr_TimeEnd7
		    END
		/* 祝祭日以外の時 */
		ELSE IF @vcr_Youbi = 1
		    BEGIN
			/* 日曜日 */
			SET @W_agstrStr = @vcr_TimeStr0
			SET @W_agstrEnd = @vcr_TimeEnd0
		    END
		/* 月曜日 */
		ELSE IF @vcr_Youbi = 2
		    BEGIN
			SET @W_agstrStr = @vcr_TimeStr1
			SET @W_agstrEnd = @vcr_TimeEnd1
		    END
		/* 火曜日 */
		ELSE IF @vcr_Youbi = 3
		    BEGIN
			SET @W_agstrStr = @vcr_TimeStr2
			SET @W_agstrEnd = @vcr_TimeEnd2
		    END
		/* 水曜日 */
		ELSE IF @vcr_Youbi = 4
		   BEGIN
			SET @W_agstrStr = @vcr_TimeStr3
			SET @W_agstrEnd = @vcr_TimeEnd3
	 	    END
		/* 木曜日 */
		ELSE IF @vcr_Youbi = 5
		    BEGIN
		 	SET @W_agstrStr = @vcr_TimeStr4
			SET @W_agstrEnd = @vcr_TimeEnd4
		    END
		/* 金曜日 */
		ELSE IF @vcr_Youbi = 6
		    BEGIN
			SET @W_agstrStr = @vcr_TimeStr5
			SET @W_agstrEnd = @vcr_TimeEnd5
		    END
		/* 土曜日 */
		ELSE IF @vcr_Youbi = 7
		    BEGIN
			SET @W_agstrStr = @vcr_TimeStr6
			SET @W_agstrEnd = @vcr_TimeEnd6
		    END
		/*出勤以外の時*/
		IF @W_agstrStr IS NULL OR @W_agstrStr = '' OR @W_agstrEnd IS NULL OR @W_agstrEnd = ''
		    BEGIN
			SET @W_agstrStr = '99:99'
			SET @W_agstrEnd = '99:99'
		    END
		/*社員M情報をﾜｰｸに登録*/
		INSERT INTO WE_従業員別ｼﾌﾄ表(
			SESSIONID,作成日時,店舗CD,店舗名称,社員CD,社員名称,社員区分,年月日
			,出力元区分,勤務区分,出勤時間,退勤時間,労働時間,人件費)
		VALUES(
			@SessionID,@SakuseiYMD,@num_JTempcd,@num_JTempnm
			,@num_Syaincd,@num_Syainnm,@num_Syainkbn,@vcr_Ymd
			,3,0,@W_agstrStr,@W_agstrEnd,0,0)
		/* カーソルCLOSE */
		Close csrSyainM
		/* カーソル削除 */
		DEALLOCATE csrSyainM
	    END
	/* レコードデータの読込 */
	FETCH NEXT FROM csrGrpWorkF INTO
		@num_JTempcd,@num_Syaincd,@vcr_Ymd
END
/* カーソルCLOSE */
Close csrGrpWorkF
/* カーソル削除 */
DEALLOCATE csrGrpWorkF


/* 他店舗へ応援の社員情報も表示 2002/04/16 by nakamoto ---s */

/*------------------------------------------------------------------------*/
/*  応援社員分を、所属店舗のほうでも表示する  	  						  */
/*	出力元区分:1 (人員配置)のみUpdate		  	  			  			  */
/*------------------------------------------------------------------------*/
IF @TempCd <> 0 
BEGIN	/* 店舗指定の場合 */
	UPDATE 
		WE_従業員別ｼﾌﾄ表
	SET 
		店舗CD = (CASE WHEN 店舗CD <> @TempCd THEN 配置店舗CD ELSE 店舗CD END)
		,店舗名称 = (CASE WHEN 店舗CD <> @TempCd THEN 配置店舗名称 ELSE 店舗名称 END)
		,配置店舗CD = 店舗CD
		,配置店舗名称 = 店舗名称
	WHERE 
		SESSIONID = @SessionID
		AND 作成日時 = @SakuseiYMD
		AND 出力元区分 = 1
		AND 店舗CD <> 配置店舗CD
	IF @@error <> 0 GOTO Error_RollBack
END
ELSE
BEGIN	/* 全店舗対象の場合 */

	/* カーソル作成 */
	DECLARE csrShift CURSOR FOR
	SELECT
		SESSIONID,作成日時
		,店舗CD,店舗名称
		,配置店舗CD,配置店舗名称
		,配置部署CD,配置部署名称
		,社員CD,社員名称,社員区分,年月日,出力元区分,勤務区分
		,出勤時間,退勤時間,労働時間,人件費
	FROM 
		WE_従業員別ｼﾌﾄ表
	WHERE 
		SESSIONID = @SessionID
		AND 作成日時 = @SakuseiYMD
		AND 出力元区分 = 1
		AND 店舗CD <> 配置店舗CD

	/* カーソルOPEN */
	OPEN csrShift
	/* レコードデータの読込 */
	FETCH NEXT FROM csrShift INTO
		@vcrSESSIONID,@vcrSakusei,@numTnpCd,@vcrTnpNm
		,@numHaichiTnpCd,@vcrHaichiTnpNm,@numHaichiBshCd,@vcrHaichiBshNm
		,@numSynCd,@vcrSynNm,@numSynKbn,@vcrYMD
		,@numSyuKbn,@numKnmKbn,@vcrSyuTime,@vcrTaTime,@mnyRoTime,@mnyJnknHi

	/* 件数分繰り返す */
	WHILE @@FETCH_STATUS <> -1
    BEGIN
			/* 応援先店舗分 */
			UPDATE 
				WE_従業員別ｼﾌﾄ表
			SET 
				配置店舗CD = 店舗CD
				,配置店舗名称 = 店舗名称
			WHERE 
				SESSIONID = @vcrSESSIONID
				AND 作成日時 = @vcrSakusei
				AND 店舗CD = @numTnpCd
				AND 社員CD = @numSynCd
				AND 年月日 = @vcrYMD
				AND 出力元区分 = @numSyuKbn
				AND 出勤時間 = @vcrSyuTime
			IF @@error <> 0 GOTO Error_RollBack
	
			/* 応援元店舗分 */
			INSERT INTO WE_従業員別ｼﾌﾄ表(
				SESSIONID,作成日時
				,店舗CD,店舗名称
				,配置店舗CD,配置店舗名称
				,配置部署CD,配置部署名称
				,社員CD,社員名称,社員区分,年月日,出力元区分,勤務区分
				,出勤時間,退勤時間,労働時間,人件費)VALUES(
				@vcrSESSIONID,@vcrSakusei
				,@numHaichiTnpCd,@vcrHaichiTnpNm
				,@numTnpCd,@vcrTnpNm
				,@numHaichiBshCd,@vcrHaichiBshNm
				,@numSynCd,@vcrSynNm,@numSynKbn,@vcrYMD
				,@numSyuKbn,@numKnmKbn,@vcrSyuTime,@vcrTaTime,@mnyRoTime,@mnyJnknHi
			)
			IF @@error <> 0 GOTO Error_RollBack
	
			/* レコードデータの読込 */
			FETCH NEXT FROM csrShift INTO
				@vcrSESSIONID,@vcrSakusei,@numTnpCd,@vcrTnpNm
				,@numHaichiTnpCd,@vcrHaichiTnpNm,@numHaichiBshCd,@vcrHaichiBshNm
				,@numSynCd,@vcrSynNm,@numSynKbn,@vcrYMD
				,@numSyuKbn,@numKnmKbn,@vcrSyuTime,@vcrTaTime,@mnyRoTime,@mnyJnknHi
	END
	/* カーソルCLOSE */
	Close csrShift
	/* カーソル削除 */
	DEALLOCATE csrShift
END

/*------------------------------------------------------------------------*/
/*	出力元区分:0 (空行)のみの店舗をDelete	  	  			  			  */
/*------------------------------------------------------------------------*/
	/* カーソル作成 */
	DECLARE csrKaraDelete CURSOR FOR
	SELECT 
		店舗CD,MAX(出力元区分) 
	FROM 
		WE_従業員別ｼﾌﾄ表
	WHERE 
		SESSIONID = @SessionID
		AND 作成日時 = @SakuseiYMD
	GROUP BY 店舗CD

	/* カーソルOPEN */
	OPEN csrKaraDelete
	/* レコードデータの読込 */
	FETCH NEXT FROM csrKaraDelete INTO
		@numTnpCd,@numSyuKbn

	/* 件数分繰り返す */
	WHILE @@FETCH_STATUS <> -1
    BEGIN
		IF @numSyuKbn = 0
		BEGIN
			DELETE FROM 
				WE_従業員別ｼﾌﾄ表
			WHERE
				SESSIONID = @SessionID
				AND 作成日時 = @SakuseiYMD
				AND 店舗CD = @numTnpCd
			IF @@error <> 0 GOTO Error_RollBack
		END

		/* レコードデータの読込 */
		FETCH NEXT FROM csrKaraDelete INTO
			@numTnpCd,@numSyuKbn
	END

	/* カーソルCLOSE */
	Close csrKaraDelete
	/* カーソル削除 */
	DEALLOCATE csrKaraDelete

/* 他店舗へ応援の社員情報も表示 2002/04/16 by nakamoto ---e */

/*------------------------------------------------------------------------*/
/*    ⑤ﾜｰｸﾃｰﾌﾞﾙの労働時間を計算	  	   	  		  					  */
/*	出力元区分:2 or 3 (ｼﾌﾄ申請・社員ﾏｽﾀ)のみUpdate		  	  			  */
/*------------------------------------------------------------------------*/
UPDATE WE_従業員別ｼﾌﾄ表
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
SELECT @intRecCnt = COUNT(*) FROM WE_従業員別ｼﾌﾄ表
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

