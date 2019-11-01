SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP PROCEDURE PE_月間ｼﾌﾄ人件費率表
GO

CREATE  PROCEDURE PE_月間ｼﾌﾄ人件費率表
	 @KigyoCd 		numeric(8,0)		/* 企業CD */
	,@TempCd 		varchar(8000)		/* 店舗CD */
	,@vcrTaisyobi  		varchar(7) 		/* 対象日(yyyy/mm) */
	,@SessionID 		varchar(20)		/* ｾｯｼｮﾝID */
	,@SakuseiYMD 		varchar(19)		/* 作成日時 */
AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PE_月間ｼﾌﾄ人件費率表
//  版数		: 001
//  機能概要		: 月間ｼﾌﾄ人件費率表WKﾃｰﾌﾞﾙの作成
//  引数		: 
//  戻り値		:
//  備考		:
//  更新履歴　		: 2001/12/21 Rev1.0.0 by 西村
//                : 2007/02/23 新勤怠人件費対応 by 飯塚
/⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*---------------*/
/*	定義	 */
/*---------------*/
/* Work編集用 */
DECLARE @intRecCnt		int							/* ﾜｰｸﾃｰﾌﾞﾙに作成されたﾚｺｰﾄﾞ数 */
DECLARE @W_agstrYmd		varchar(10)					/* 年月日 */
DECLARE @W_agnumTempCnt		int						/* 店舗ｶｳﾝﾄ */
DECLARE @W_agvcrTemp		varchar(1000)			/* 店舗CD(0000) */
DECLARE @W_agnumCnt		int							/* ｶｳﾝﾄ */
DECLARE @W_agnumTemp		numeric(8,0)			/* 店舗CD */
DECLARE @W_agstrYmdFrom		varchar(10)				/* 年月日 */
DECLARE @W_agstrYmdTo		varchar(10)				/* 年月日 */
DECLARE @W_agstrTaishoYm		varchar(10)				/* 対象年月 */
DECLARE @W_agnumHasu		int						/* 金額計算端数 */
/*ｶｰｿﾙ用*/
DECLARE @vcr_Tempcd 		varchar(4)				/* 店舗CD */
DECLARE @num_Tempcd 		numeric(8,0)			/* 店舗CD */
DECLARE @vcr_Tempnm 		varchar(50)				/* 店舗名称 */
DECLARE @vcr_Ymd		varchar(10)					/* 年月日 */
DECLARE @num_Yosan 		numeric(13,0)				/* 売上予算金額 */
DECLARE @num_Jinkenhi 		numeric(13,0)			/* 人件費 */
DECLARE @num_Sninzu 		numeric(13,0)			/* ｼﾌﾄ人数 */
DECLARE @num_Sjikan 		numeric(13,0)			/* ｼﾌﾄ時間 */
DECLARE @num_Hasu   		numeric(1,0)			/* 金額計算端数 */

/*-----------------------*/
/*	初期処理	 */
/*-----------------------*/

BEGIN TRANSACTION		/* トランザクション */	

/* 抽出対象の店舗・店舗ｶｳﾝﾄ取得 */
IF @TempCd = '0'
    BEGIN
	SET @W_agvcrTemp = ''
	SET @W_agnumTempCnt = 0

	/*M_企業から店舗取得*/
	/* カーソル作成 */
	DECLARE csrTempM CURSOR FOR
	   	SELECT SUBSTRING(CONVERT(varchar,10000 + 店舗CD),2,4) AS 店舗CD
	   	FROM M_店舗 
		WHERE 企業CD = @KigyoCd
	   	ORDER BY 店舗CD

	/* カーソルOPEN */
	OPEN csrTempM
	/* レコードデータの読込 */
	FETCH NEXT FROM csrTempM INTO @vcr_Tempcd

	/* 件数分繰り返す */
	WHILE @@FETCH_STATUS <> -1
	    BEGIN
		SET @W_agvcrTemp = @W_agvcrTemp + @vcr_Tempcd
		SET @W_agnumTempCnt = @W_agnumTempCnt + 1
		/* レコードデータの読込 */
		FETCH NEXT FROM csrTempM INTO @vcr_Tempcd
	    END
	/* カーソルCLOSE */
	Close csrTempM
	/* カーソル削除 */
	DEALLOCATE csrTempM
    END
ELSE
    BEGIN
	SET @W_agvcrTemp = @TempCd
	SET @W_agnumTempCnt = LEN(@TempCd) / 4
    END

    BEGIN
	SET @W_agnumHasu = ''

	/*M_勤怠基本から金額計算端数取得*/
	/* カーソル作成 */
	DECLARE csrTempM2 CURSOR FOR
	   	SELECT 金額計算端数
	   	FROM M_勤怠基本
		WHERE 企業CD = @KigyoCd

	/* カーソルOPEN */
	OPEN csrTempM2
	/* レコードデータの読込 */
	FETCH NEXT FROM csrTempM2 INTO @num_Hasu

  /* 件数分繰り返す */
  WHILE @@FETCH_STATUS <> -1
    BEGIN
	SET @W_agnumHasu = @num_Hasu
	/* レコードデータの読込 */
	FETCH NEXT FROM csrTempM2 INTO @num_Hasu
    END
	/* カーソルCLOSE */
	Close csrTempM2
	/* カーソル削除 */
	DEALLOCATE csrTempM2
    END

/*-----------------------*/
/*	主処理	 	 */
/*-----------------------*/
/*------------------------------------------------------------------------*/
/* 	    　ﾜｰｸﾃｰﾌﾞﾙへ対象店舗の一ヶ月分の全ﾚｺｰﾄﾞを作成		  */
/*------------------------------------------------------------------------*/
SET @W_agnumCnt = 0
WHILE @W_agnumCnt < @W_agnumTempCnt
    BEGIN
	/* 店舗CDｾｯﾄ */
	SET @vcr_Tempcd = SUBSTRING(@W_agvcrTemp,4 * @W_agnumCnt + 1,4)
	/* 対象年月ｾｯﾄ */
  SET @W_agstrTaishoYm = SUBSTRING(@vcrTaisyobi,1,4) + '年' + CAST((CAST(SUBSTRING(@vcrTaisyobi,6,2) AS NUMERIC(2))) AS varchar(2)) + '月'
  --SET @W_agstrTaishoYm = CAST(SUBSTRING(@vcrTaisyobi,6,2) AS NUMERIC(2))
	/* 対象月の初日・末日ｾｯﾄ */
	SET @W_agstrYmdFrom = @vcrTaisyobi + '/01'
	SET @W_agstrYmdTo = CONVERT(VARCHAR,DATEADD(Day,-1,DATEADD(Month,1,@W_agstrYmdFrom)), 111)
	
	/* 一ヶ月分の全ﾚｺｰﾄﾞを作成 */
	SET @W_agstrYmd = @W_agstrYmdFrom
	WHILE @W_agstrYmd <= @W_agstrYmdTo
	    BEGIN
			INSERT INTO WE_月間ｼﾌﾄ人件費率表(
				SESSIONID,作成日時,企業CD,企業名称,店舗CD,年月日,店舗名称,売上予算,人件費,ｼﾌﾄ人数,ｼﾌﾄ時間,対象年月) 
				VALUES(@Sessionid,@Sakuseiymd,@KigyoCd,NULL,@vcr_Tempcd,@W_agstrYmd,NULL,0,0,0,0,@W_agstrTaishoYm )
			/* 日付のｶｳﾝﾄ↑ */
			SET @W_agstrYmd = CONVERT(VARCHAR,DATEADD(Day,1,@W_agstrYmd), 111)
	    END
		SET @W_agnumCnt = @W_agnumCnt + 1
	END
/*------------------------------------------------------------------------*/
/*   	ﾜｰｸﾃｰﾌﾞﾙの店舗名称・売上予算・人件費・ｼﾌﾄ人数・ｼﾌﾄ時間を更新      */
/*------------------------------------------------------------------------*/

	/* ﾜｰｸﾃｰﾌﾞﾙの企業名称・店舗名称・売上予算更新・人件費・ｼﾌﾄ人数・ｼﾌﾄ時間更新 */
	UPDATE WE_月間ｼﾌﾄ人件費率表 SET 
		店舗名称 = M_店舗.店舗名称
		,企業名称 = M_企業.企業略称
		,売上予算 =  ISNULL(SUB_A.金額,0)
    -- 金額計算端数 0:切上 1:切捨 2:四捨五入
		,人件費 =  CASE WHEN ISNULL(SUB_B.人件費,0) IS NULL THEN 0 ELSE 
				(CASE WHEN @W_agnumHasu = 0 THEN CEILING(ISNULL(SUB_B.人件費,0)) ELSE 
				(CASE WHEN @W_agnumHasu = 1 THEN FLOOR(ISNULL(SUB_B.人件費,0)) ELSE 
				(CASE WHEN @W_agnumHasu = 2 THEN ROUND(ISNULL(SUB_B.人件費,0),0) END) END) END) END
		,ｼﾌﾄ人数 = ISNULL(人数,0)
		,ｼﾌﾄ時間 = ISNULL(SUB_B.労働時間,0)
	FROM WE_月間ｼﾌﾄ人件費率表
	  LEFT JOIN M_企業
		    ON WE_月間ｼﾌﾄ人件費率表.企業CD = M_企業.企業CD
	  LEFT JOIN M_店舗
		    ON WE_月間ｼﾌﾄ人件費率表.企業CD = M_店舗.企業CD
			  AND WE_月間ｼﾌﾄ人件費率表.店舗CD =M_店舗.店舗CD
    LEFT JOIN (SELECT 金額,企業CD,店舗CD,売上日
				  FROM A_日別売上予算F WHERE 企業CD = @KigyoCd) SUB_A	  
		    ON WE_月間ｼﾌﾄ人件費率表.企業CD = SUB_A.企業CD
			  AND WE_月間ｼﾌﾄ人件費率表.店舗CD =SUB_A.店舗CD
			  AND WE_月間ｼﾌﾄ人件費率表.年月日 =SUB_A.売上日
    LEFT JOIN (SELECT 企業CD,店舗CD,SUM(人件費) AS 人件費,SUM(労働時間) AS 労働時間,年月日,COUNT(*) AS 人数
				  FROM (SELECT 企業CD,店舗CD,SUM(人件費) AS 人件費,SUM(労働時間) AS 労働時間,社員CD,年月日 
				        FROM E_人員配置F  WHERE 企業CD = @KigyoCd
				        GROUP BY 企業CD,店舗CD,年月日,社員CD) SUB_B2
				  GROUP BY 企業CD,店舗CD,年月日) SUB_B 
		    ON WE_月間ｼﾌﾄ人件費率表.企業CD = SUB_B.企業CD
			  AND WE_月間ｼﾌﾄ人件費率表.店舗CD =SUB_B.店舗CD
			  AND WE_月間ｼﾌﾄ人件費率表.年月日 =SUB_B.年月日
	WHERE SESSIONID = @SessionID AND 作成日時 = @SakuseiYMD

/*------------------------------------------------------------------------*/
/*   	ﾃﾞｰﾀがない時ﾚｺｰﾄﾞを削除      					  */
/*------------------------------------------------------------------------*/
/* カーソル作成 */
DECLARE csrWorkF2 CURSOR FOR
	SELECT 店舗CD,SUM(売上予算) AS 売上予算,SUM(人件費) AS 人件費 
	,SUM(ｼﾌﾄ人数) AS ｼﾌﾄ人数,SUM(ｼﾌﾄ時間) AS ｼﾌﾄ時間
	FROM WE_月間ｼﾌﾄ人件費率表 
	WHERE SESSIONID = @SessionID AND 作成日時 = @SakuseiYMD
	GROUP BY 店舗CD

/* カーソルOPEN */
OPEN csrWorkF2
/* レコードデータの読込 */
FETCH NEXT FROM csrWorkF2 INTO @num_Tempcd,@num_Yosan,@num_Jinkenhi,@num_Sninzu,@num_Sjikan

/* 件数分繰り返す */
WHILE @@FETCH_STATUS <> -1
    BEGIN
	IF @num_Yosan = 0 AND @num_Jinkenhi = 0 AND @num_Sninzu = 0 AND @num_Sjikan= 0	
	    BEGIN
		DELETE FROM WE_月間ｼﾌﾄ人件費率表
		WHERE SESSIONID = @SessionID AND 作成日時 = @SakuseiYMD
		AND 店舗CD = @num_Tempcd
	    END
	
    	/* レコードデータの読込 */
	FETCH NEXT FROM csrWorkF2 INTO @num_Tempcd,@num_Yosan,@num_Jinkenhi,@num_Sninzu,@num_Sjikan
    END

/* カーソルCLOSE */
Close csrWorkF2
/* カーソル削除 */
DEALLOCATE csrWorkF2

/* コミット */
	COMMIT TRANSACTION
		
---=======================================================================
---    ⑥ﾜｰｸﾃｰﾌﾞﾙのﾚｺｰﾄﾞ数を返す	  	   	  		  					  
---		ｻｰﾊﾞｰがﾄﾗﾌｨｯｸ状態の時ﾌﾟﾛｼｰｼﾞｬ実行後にAsp側でﾜｰｸﾃｰﾌﾞﾙのﾚｺｰﾄﾞ数を	  
---		ｶｳﾝﾄすると0件となるため											  
---※新規作成時@@errorは[21502]が最大値なので、正常終了時は100000以上を戻す										  */
---=======================================================================
SELECT @intRecCnt = COUNT(*) FROM WE_月間ｼﾌﾄ人件費率表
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

