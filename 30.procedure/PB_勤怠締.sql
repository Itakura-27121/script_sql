if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PB_勤怠締]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PB_勤怠締]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO



CREATE  PROCEDURE PB_勤怠締
	 @KigyoCd int				/* 企業CD */
	,@Kbn int					/* 区分(0:社員,1:ＰＡ,2:全員) */
	,@Nengetu varchar(7)		/* 対象締月度 */
	,@FirstDay varchar(10)		/* 対象締年月開始日 */
	,@EndDay varchar(10)		/* 対象締年月終了日 */
	,@UserID varchar(8)			/* ﾕｰｻﾞID */

AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PB_勤怠締
//  版数		: 001
//  機能概要	: 勤怠締処理
//  引数		: 
//  戻り値		:
//  備考		:
//  更新履歴　	: 2001/10/30 Rev 1.0.0 by 山村
//  更新履歴　	: 2001/11/07 Rev 1.0.1 by 山村
//  更新履歴　	: 2011/07/04 Rev 11.7.4 勤怠締集計のﾏｽﾀ単価も登録対象とする by 鈴木
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*		定義		*/
/*------------------*/

/* 共通変数 */
DECLARE @varSysDate		varchar(19)		/* ｼｽﾃﾑ日付 */
DECLARE @varDate		varchar(7)		/* 1ヶ月前年月度 */
DECLARE @intError		int				/* ｴﾗｰｺｰﾄﾞ */
DECLARE	@ExecuteNo		int				/* 実行ｺｰﾄﾞ */
DECLARE @R_value		int				/* 戻り値 */
DECLARE @intResult		int		        /* 検索結果 */
DECLARE @varResult		varchar(7)      /* 検索結果 */
DECLARE @varSQL			varchar(2000)   /* SQL */
DECLARE @intDay			int				/* 日付ｶｳﾝﾄ */

/*------------------*/
/*	 	処理		*/
/*------------------*/

BEGIN TRANSACTION	/* トランザクション */

	/* 勤怠データチェック */
	SET @ExecuteNo = 10		/*実行番号ｾｯﾄ*/
	SET @intResult = NULL
 	
	SELECT @intResult =	B_勤怠F.企業CD FROM B_勤怠F
		INNER JOIN M_社員
		ON		B_勤怠F.企業CD = M_社員.企業CD
		AND 	B_勤怠F.社員CD = M_社員.社員CD
		WHERE 	B_勤怠F.企業CD = @KigyoCd
		AND 	勤務区分 IN (0,1)
		AND		実労働時間 = 0
		AND 	年月日 BETWEEN @FirstDay AND @EndDay 
		AND     社員区分 BETWEEN (CASE WHEN @Kbn = 1 THEN 1 ELSE 0 END) AND (CASE WHEN @Kbn = 0 THEN 0 ELSE 2 END)
		
	IF NOT @intResult IS NULL 
		GOTO Error_RollBack

	/* 応援データチェック */
	SET @ExecuteNo = 20		/*実行番号ｾｯﾄ*/
	SET @intResult = NULL

	SELECT @intResult =	B_応援F.企業CD FROM B_応援F
		INNER JOIN M_社員
		ON		B_応援F.企業CD = M_社員.企業CD
		AND 	B_応援F.社員CD = M_社員.社員CD
		LEFT JOIN B_勤怠F
		ON		B_応援F.企業CD = B_勤怠F.企業CD
		AND 	B_応援F.社員CD = B_勤怠F.社員CD
		AND     B_応援F.年月日 = B_勤怠F.年月日
		WHERE 	B_応援F.企業CD = @KigyoCd
		AND 	B_応援F.年月日 BETWEEN @FirstDay AND @EndDay 
		AND 	(NOT((B_勤怠F.出勤時間<>'' AND B_勤怠F.退勤時間<>'') 
		AND 	((B_勤怠F.出勤時間 <= B_応援F.応援開始時間 AND B_勤怠F.退勤時間 >= B_応援F.応援終了時間) 
		OR 		(B_勤怠F.退勤時間 >= B_応援F.応援開始時間 AND B_勤怠F.退勤時間 >= B_応援F.応援終了時間 
				AND B_勤怠F.出勤時間 >= B_勤怠F.退勤時間) 
		OR 		(B_勤怠F.出勤時間 <= B_応援F.応援開始時間 AND B_勤怠F.出勤時間 <= B_応援F.応援終了時間 
				AND B_勤怠F.出勤時間 >= B_勤怠F.退勤時間))) 
		OR 		(B_勤怠F.出勤時間 IS NULL OR B_勤怠F.退勤時間 IS NULL)) 
		AND     社員区分 BETWEEN (CASE WHEN @Kbn = 1 THEN 1 ELSE 0 END) AND (CASE WHEN @Kbn = 0 THEN 0 ELSE 2 END)
		
	IF NOT @intResult IS NULL 
		GOTO Error_RollBack

	/* 勤怠締チェック */
	SET @ExecuteNo = 90		/*実行番号ｾｯﾄ*/
	SET @varResult = NULL

	SELECT @varResult =	(CASE WHEN @Kbn = 1 THEN 締年月度PA ELSE 締年月度 END )
		FROM B_勤怠締F
		WHERE 	B_勤怠締F.企業CD = @KigyoCd
		
	IF NOT @varResult IS NULL AND @varResult >= @Nengetu
		GOTO Error_RollBack

	/* 勤怠締F更新 */
	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')			/* SYSTEM日付取得 */
	SET @ExecuteNo = 99		/*実行番号ｾｯﾄ*/

	UPDATE B_勤怠締F SET
		締年月度 = (CASE WHEN @Kbn = 1 THEN 締年月度 ELSE @Nengetu END),
		締年月度PA = (CASE WHEN @Kbn = 0 THEN 締年月度PA ELSE @Nengetu END),
		ﾕｰｻﾞID = @UserID,
		更新日付 = @varSysDate
	WHERE 
		企業CD = @KigyoCd

	SELECT @intError = @@error
	IF @intError <> 0 GOTO Error_RollBack

COMMIT TRANSACTION		/* コミット */

BEGIN TRANSACTION	/* トランザクション */

	/* 勤怠締集計F更新 */
	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')			/* SYSTEM日付取得 */
	SET @ExecuteNo = 99		/*実行番号ｾｯﾄ*/
	SET @varDate = SUBSTRING(REPLACE(CONVERT(varchar,dateadd (Month,-1,@Nengetu + '/01'),120),'-','/'),1,7)
	SET @intDay = DATEDIFF(d,@FirstDay,@EndDay) + 1

	INSERT INTO B_勤怠締集計F (
				企業CD,
				年月,
				社員CD,
				社員区分,
				氏名,
				区分0件数,
				区分1件数,
				区分2件数,
				区分3件数,
				区分4件数,
				区分5件数,
				区分6件数,
				区分7件数,
				区分8件数,
				区分9件数,
				区分10件数,
				実労働時間,
				単価1時間,
				単価2時間,
				単価3時間,
				単価4時間,
				単価1金額,
				単価2金額,
				単価3金額,
				単価4金額,
				休憩1時間,
				休憩2時間,
				休憩3時間,
				普通残業時間,
				深夜残業時間,
				休出残業時間,
				遅刻時間,
				早退時間,
				人件費,
				人件費累計,
				単価1,
				単価2,
				単価3,
				単価4,
				新単価開始日,
				新単価1,
				新単価2,
				新単価3,
				新単価4,
				ﾏｽﾀ単価1,
				ﾏｽﾀ単価2,
				ﾏｽﾀ単価3,
				ﾏｽﾀ単価4,
				ﾏｽﾀ新単価1,
				ﾏｽﾀ新単価2,
				ﾏｽﾀ新単価3,
				ﾏｽﾀ新単価4,
				ﾕｰｻﾞID,
				更新日付)
	SELECT 
				M_社員.企業CD,
				@Nengetu,
				M_社員.社員CD,
				M_社員.社員区分,
				M_社員.氏名,
				CASE WHEN CNT_勤務区分.通常 IS NULL THEN 0 ELSE CNT_勤務区分.通常 END,
				CASE WHEN CNT_勤務区分.休出 IS NULL THEN 0 ELSE CNT_勤務区分.休出 END,
				CASE WHEN M_社員.入社年月日 < @FirstDay THEN @intDay
				ELSE DATEDIFF(d,M_社員.入社年月日,@EndDay) + 1 END
				- CASE WHEN CNT_勤務区分.通常 IS NULL THEN 0 ELSE CNT_勤務区分.通常 END
				- CASE WHEN CNT_勤務区分.休出 IS NULL THEN 0 ELSE CNT_勤務区分.休出 END
				- CASE WHEN CNT_勤務区分.有給 IS NULL THEN 0 ELSE CNT_勤務区分.有給 END
				- CASE WHEN CNT_勤務区分.代休 IS NULL THEN 0 ELSE CNT_勤務区分.代休 END
				- CASE WHEN CNT_勤務区分.欠勤 IS NULL THEN 0 ELSE CNT_勤務区分.欠勤 END
				- CASE WHEN CNT_勤務区分.忌引 IS NULL THEN 0 ELSE CNT_勤務区分.忌引 END
				- CASE WHEN CNT_勤務区分.区分7 IS NULL THEN 0 ELSE CNT_勤務区分.区分7 END
				- CASE WHEN CNT_勤務区分.区分8 IS NULL THEN 0 ELSE CNT_勤務区分.区分8 END
				- CASE WHEN CNT_勤務区分.区分9 IS NULL THEN 0 ELSE CNT_勤務区分.区分9 END
				- CASE WHEN CNT_勤務区分.区分10 IS NULL THEN 0 ELSE CNT_勤務区分.区分10 END,
				CASE WHEN CNT_勤務区分.有給 IS NULL THEN 0 ELSE CNT_勤務区分.有給 END,
				CASE WHEN CNT_勤務区分.代休 IS NULL THEN 0 ELSE CNT_勤務区分.代休 END,
				CASE WHEN CNT_勤務区分.欠勤 IS NULL THEN 0 ELSE CNT_勤務区分.欠勤 END,
				CASE WHEN CNT_勤務区分.忌引 IS NULL THEN 0 ELSE CNT_勤務区分.忌引 END,
				CASE WHEN CNT_勤務区分.区分7 IS NULL THEN 0 ELSE CNT_勤務区分.区分7 END,
				CASE WHEN CNT_勤務区分.区分8 IS NULL THEN 0 ELSE CNT_勤務区分.区分8 END,
				CASE WHEN CNT_勤務区分.区分9 IS NULL THEN 0 ELSE CNT_勤務区分.区分9 END,
				CASE WHEN CNT_勤務区分.区分10 IS NULL THEN 0 ELSE CNT_勤務区分.区分10 END,
				CASE WHEN SUM_勤怠.実労働時間 IS NULL THEN 0 ELSE SUM_勤怠.実労働時間 END,
				CASE WHEN SUM_勤怠.単価1時間 IS NULL THEN 0 ELSE SUM_勤怠.単価1時間 END,
				CASE WHEN SUM_勤怠.単価2時間 IS NULL THEN 0 ELSE SUM_勤怠.単価2時間 END,
				CASE WHEN SUM_勤怠.単価3時間 IS NULL THEN 0 ELSE SUM_勤怠.単価3時間 END,
				CASE WHEN SUM_勤怠.単価4時間 IS NULL THEN 0 ELSE SUM_勤怠.単価4時間 END,
				CASE WHEN SUM_勤怠.単価1 IS NULL THEN 0 ELSE SUM_勤怠.単価1 END,
				CASE WHEN SUM_勤怠.単価2 IS NULL THEN 0 ELSE SUM_勤怠.単価2 END,
				CASE WHEN SUM_勤怠.単価3 IS NULL THEN 0 ELSE SUM_勤怠.単価3 END,
				CASE WHEN SUM_勤怠.単価4 IS NULL THEN 0 ELSE SUM_勤怠.単価4 END,
				CASE WHEN SUM_勤怠.休憩1時間 IS NULL THEN 0 ELSE SUM_勤怠.休憩1時間 END,
				CASE WHEN SUM_勤怠.休憩2時間 IS NULL THEN 0 ELSE SUM_勤怠.休憩2時間 END,
				CASE WHEN SUM_勤怠.休憩3時間 IS NULL THEN 0 ELSE SUM_勤怠.休憩3時間 END,
				CASE WHEN SUM_勤怠.普通残業時間 IS NULL THEN 0 ELSE SUM_勤怠.普通残業時間 END,
				CASE WHEN SUM_勤怠.深夜残業時間 IS NULL THEN 0 ELSE SUM_勤怠.深夜残業時間 END,
				CASE WHEN SUM_勤怠.休出残業時間 IS NULL THEN 0 ELSE SUM_勤怠.休出残業時間 END,
				CASE WHEN SUM_勤怠.遅刻時間 IS NULL THEN 0 ELSE SUM_勤怠.遅刻時間 END,
				CASE WHEN SUM_勤怠.早退時間 IS NULL THEN 0 ELSE SUM_勤怠.早退時間 END,
				(CASE WHEN SUM_勤怠.日人件費 IS NULL THEN 0 ELSE SUM_勤怠.日人件費 END), 
				(CASE WHEN WK_人件費累計.人件費累計 IS NULL THEN 0 ELSE WK_人件費累計.人件費累計 END) +
				(CASE WHEN SUM_勤怠2.日人件費 IS NULL THEN 0 ELSE SUM_勤怠2.日人件費 END) +
				(CASE WHEN SUBSTRING(@varDate,6,2)='12' THEN
					(CASE WHEN SUM_勤怠累計.日人件費 IS NULL THEN 0 ELSE SUM_勤怠累計.日人件費 END) ELSE 0 END), 
				M_社員.単価1,
				M_社員.単価2,
				M_社員.単価3,
				M_社員.単価4,
				M_社員.新単価開始日,
				M_社員.新単価1,
				M_社員.新単価2,
				M_社員.新単価3,
				M_社員.新単価4,
				M_社員.単価1,
				M_社員.単価2,
				M_社員.単価3,
				M_社員.単価4,
				M_社員.新単価1,
				M_社員.新単価2,
				M_社員.新単価3,
				M_社員.新単価4,
			    @UserID,	
				@varSysDate
		
		FROM	M_社員
		LEFT JOIN 
				(SELECT B_勤怠F.企業CD,B_勤怠F.社員CD,SUM(実労働時間) AS 実労働時間,SUM(単価1時間) AS 単価1時間,
			     		SUM(単価2時間) AS 単価2時間,SUM(単価3時間) AS 単価3時間,SUM(単価4時間) AS 単価4時間,
				 		SUM(休憩1時間) AS 休憩1時間,SUM(休憩2時間) AS 休憩2時間,SUM(休憩3時間) AS 休憩3時間,
				 		SUM(普通残業時間) AS 普通残業時間,SUM(深夜残業時間) AS 深夜残業時間,SUM(休出残業時間) AS 休出残業時間,
			     		SUM(B_勤怠F.遅刻時間) AS 遅刻時間,SUM(B_勤怠F.早退時間) AS 早退時間,
						SUM(単価1時間 * (CASE WHEN 年月日 < 新単価開始日 THEN 単価1 ELSE 新単価1 END)) AS 単価1, 
						SUM(単価2時間 * (CASE WHEN 年月日 < 新単価開始日 THEN 単価2 ELSE 新単価2 END)) AS 単価2, 
						SUM(単価3時間 * (CASE WHEN 年月日 < 新単価開始日 THEN 単価3 ELSE 新単価3 END)) AS 単価3, 
						SUM(単価4時間 * (CASE WHEN 年月日 < 新単価開始日 THEN 単価4 ELSE 新単価4 END)) AS 単価4, 
 						SUM(ROUND(単価1時間 * (CASE WHEN 年月日 < 新単価開始日 THEN 単価1 ELSE 新単価1 END)
						 +  単価2時間 * (CASE WHEN 年月日 < 新単価開始日 THEN 単価2 ELSE 新単価2 END)
						 +  単価3時間 * (CASE WHEN 年月日 < 新単価開始日 THEN 単価3 ELSE 新単価3 END)
						 +  単価4時間 * (CASE WHEN 年月日 < 新単価開始日 THEN 単価4 ELSE 新単価4 END)
						 + (CASE WHEN 金額計算端数=2 THEN 0 ELSE CASE WHEN 金額計算端数=0 THEN 0.49 ELSE -0.49 END END),0)
 						) AS 日人件費
				FROM B_勤怠F 
				LEFT JOIN M_社員 ON M_社員.企業CD = B_勤怠F.企業CD 
								AND M_社員.社員CD = B_勤怠F.社員CD 
				INNER JOIN M_勤怠基本 ON B_勤怠F.企業CD = M_勤怠基本.企業CD
				WHERE  年月日 BETWEEN @FirstDay AND @EndDay
				GROUP BY B_勤怠F.企業CD,B_勤怠F.社員CD) SUM_勤怠
		ON	M_社員.企業CD = SUM_勤怠.企業CD 
		AND M_社員.社員CD = SUM_勤怠.社員CD 
		LEFT JOIN 
				(SELECT B_勤怠F.企業CD,B_勤怠F.社員CD,SUM(実労働時間) AS 実労働時間,SUM(単価1時間) AS 単価1時間,
			     		SUM(単価2時間) AS 単価2時間,SUM(単価3時間) AS 単価3時間,SUM(単価4時間) AS 単価4時間,
				 		SUM(休憩1時間) AS 休憩1時間,SUM(休憩2時間) AS 休憩2時間,SUM(休憩3時間) AS 休憩3時間,
				 		SUM(普通残業時間) AS 普通残業時間,SUM(深夜残業時間) AS 深夜残業時間,SUM(休出残業時間) AS 休出残業時間,
			     		SUM(B_勤怠F.遅刻時間) AS 遅刻時間,SUM(B_勤怠F.早退時間) AS 早退時間,
						SUM(単価1時間 * (CASE WHEN 年月日 < 新単価開始日 THEN 単価1 ELSE 新単価1 END)) AS 単価1, 
						SUM(単価2時間 * (CASE WHEN 年月日 < 新単価開始日 THEN 単価2 ELSE 新単価2 END)) AS 単価2, 
						SUM(単価3時間 * (CASE WHEN 年月日 < 新単価開始日 THEN 単価3 ELSE 新単価3 END)) AS 単価3, 
						SUM(単価4時間 * (CASE WHEN 年月日 < 新単価開始日 THEN 単価4 ELSE 新単価4 END)) AS 単価4, 
 						SUM(ROUND(単価1時間 * (CASE WHEN 年月日 < 新単価開始日 THEN 単価1 ELSE 新単価1 END)
						 +  単価2時間 * (CASE WHEN 年月日 < 新単価開始日 THEN 単価2 ELSE 新単価2 END)
						 +  単価3時間 * (CASE WHEN 年月日 < 新単価開始日 THEN 単価3 ELSE 新単価3 END)
						 +  単価4時間 * (CASE WHEN 年月日 < 新単価開始日 THEN 単価4 ELSE 新単価4 END)
						 + (CASE WHEN 金額計算端数=2 THEN 0 ELSE CASE WHEN 金額計算端数=0 THEN 0.49 ELSE -0.49 END END),0)
 						) AS 日人件費
				FROM B_勤怠F 
				LEFT JOIN M_社員 ON M_社員.企業CD = B_勤怠F.企業CD 
								AND M_社員.社員CD = B_勤怠F.社員CD 
				INNER JOIN M_勤怠基本 ON B_勤怠F.企業CD = M_勤怠基本.企業CD
				WHERE  年月日 BETWEEN @FirstDay AND @EndDay
				AND    年月日 BETWEEN SUBSTRING(@Nengetu,1,5) + '01/01' AND SUBSTRING(@Nengetu,1,5) + '12/31'
				GROUP BY B_勤怠F.企業CD,B_勤怠F.社員CD) SUM_勤怠2
		ON	M_社員.企業CD = SUM_勤怠2.企業CD 
		AND M_社員.社員CD = SUM_勤怠2.社員CD 
		LEFT JOIN
				(SELECT 企業CD,社員CD,(CASE WHEN SUBSTRING(@varDate,6,2)='12' THEN 0 ELSE 人件費累計 END) AS 人件費累計
				 FROM B_勤怠締集計F WHERE 年月 = @varDate) WK_人件費累計
		ON	M_社員.企業CD = WK_人件費累計.企業CD 
		AND M_社員.社員CD = WK_人件費累計.社員CD 
		LEFT JOIN 
				(SELECT B_勤怠F.企業CD,B_勤怠F.社員CD,
					(CASE WHEN WK_人件費.社員CD IS NULL THEN
 						SUM(ROUND(B_勤怠F.単価1時間 * (CASE WHEN 年月日 < M_社員.新単価開始日 THEN M_社員.単価1 ELSE M_社員.新単価1 END)
					 +  B_勤怠F.単価2時間 * (CASE WHEN 年月日 < M_社員.新単価開始日 THEN M_社員.単価2 ELSE M_社員.新単価2 END)
					 +  B_勤怠F.単価3時間 * (CASE WHEN 年月日 < M_社員.新単価開始日 THEN M_社員.単価3 ELSE M_社員.新単価3 END)
					 +  B_勤怠F.単価4時間 * (CASE WHEN 年月日 < M_社員.新単価開始日 THEN M_社員.単価4 ELSE M_社員.新単価4 END)
					 + (CASE WHEN 金額計算端数=2 THEN 0 ELSE CASE WHEN 金額計算端数=0 THEN 0.49 ELSE -0.49 END END),0)) 
					 ELSE
 						SUM(ROUND(B_勤怠F.単価1時間 * (CASE WHEN 年月日 < WK_人件費.新単価開始日 THEN WK_人件費.単価1 ELSE WK_人件費.新単価1 END)
					 +  B_勤怠F.単価2時間 * (CASE WHEN 年月日 < WK_人件費.新単価開始日 THEN WK_人件費.単価2 ELSE WK_人件費.新単価2 END)
					 +  B_勤怠F.単価3時間 * (CASE WHEN 年月日 < WK_人件費.新単価開始日 THEN WK_人件費.単価3 ELSE WK_人件費.新単価3 END)
					 +  B_勤怠F.単価4時間 * (CASE WHEN 年月日 < WK_人件費.新単価開始日 THEN WK_人件費.単価4 ELSE WK_人件費.新単価4 END)
					 + (CASE WHEN 金額計算端数=2 THEN 0 ELSE CASE WHEN 金額計算端数=0 THEN 0.49 ELSE -0.49 END END),0)) END) 
				AS 日人件費
				FROM B_勤怠F 
				LEFT JOIN M_社員 ON M_社員.企業CD = B_勤怠F.企業CD 
								AND M_社員.社員CD = B_勤怠F.社員CD 
				LEFT JOIN 
					(SELECT * FROM B_勤怠締集計F WHERE 年月 = @varDate) WK_人件費
				ON	B_勤怠F.企業CD = WK_人件費.企業CD 
				AND B_勤怠F.社員CD = WK_人件費.社員CD 
				INNER JOIN M_勤怠基本 ON B_勤怠F.企業CD = M_勤怠基本.企業CD
				WHERE  年月日 < @FirstDay 
				AND    年月日 >= SUBSTRING(@Nengetu,1,5) + '01/01' 
				GROUP BY B_勤怠F.企業CD,B_勤怠F.社員CD,WK_人件費.社員CD) SUM_勤怠累計
		ON	M_社員.企業CD = SUM_勤怠累計.企業CD 
		AND M_社員.社員CD = SUM_勤怠累計.社員CD 
		LEFT JOIN
				(SELECT 企業CD,社員CD,
						SUM(CASE WHEN 勤務区分=0 THEN 1 ELSE 0 END) as 通常,
						SUM(CASE WHEN 勤務区分=1 THEN 1 ELSE 0 END) as 休出,
						SUM(CASE WHEN 勤務区分=3 THEN 1 ELSE 0 END) as 有給, 
						SUM(CASE WHEN 勤務区分=4 THEN 1 ELSE 0 END) as 代休,
						SUM(CASE WHEN 勤務区分=5 THEN 1 ELSE 0 END) as 欠勤,
						SUM(CASE WHEN 勤務区分=6 THEN 1 ELSE 0 END) as 忌引,
						SUM(CASE WHEN 勤務区分=7 THEN 1 ELSE 0 END) as 区分7, 
						SUM(CASE WHEN 勤務区分=8 THEN 1 ELSE 0 END) as 区分8,
						SUM(CASE WHEN 勤務区分=9 THEN 1 ELSE 0 END) as 区分9,
						SUM(CASE WHEN 勤務区分=10 THEN 1 ELSE 0 END) as 区分10
				FROM B_勤怠F 
				WHERE 年月日 BETWEEN @FirstDay AND @EndDay
				GROUP BY B_勤怠F.企業CD,社員CD) CNT_勤務区分
				ON M_社員.企業CD = CNT_勤務区分.企業CD AND M_社員.社員CD = CNT_勤務区分.社員CD	

		WHERE M_社員.企業CD = @KigyoCd
		AND     社員区分 BETWEEN (CASE WHEN @Kbn = 1 THEN 1 ELSE 0 END) AND (CASE WHEN @Kbn = 0 THEN 0 ELSE 2 END)
		AND     入社年月日 <= SUBSTRING(REPLACE(CONVERT(varchar,DATEADD (Day,7,@EndDay),120),'-','/'),1,10)
		AND     退社年月日 >= SUBSTRING(REPLACE(CONVERT(varchar,DATEADD (Day,-7,@FirstDay),120),'-','/'),1,10)

	SELECT @intError = @@error
	IF @intError <> 0 GOTO Error_RollBack

	/*従業員マスタ単価ずらし*/
	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')			/* SYSTEM日付取得 */
	SET @ExecuteNo = 99		/*実行番号ｾｯﾄ*/

	UPDATE 	M_社員 SET
		店舗CD = 新店舗CD,
		部署CD = 新部署CD,
		新部署CD = 0,
		新店舗CD = 0,
		新店舗開始日 = '9999/99/99',
		ﾕｰｻﾞID = @UserID,
		更新日付 = @varSysDate
	WHERE 
		企業CD = @KigyoCd
		AND 社員区分 BETWEEN (CASE WHEN @Kbn = 1 THEN 1 ELSE 0 END) AND (CASE WHEN @Kbn = 0 THEN 0 ELSE 2 END)
		AND 新店舗開始日 <= REPLACE(CONVERT(varchar,dateadd (Day,1,@EndDay),120),'-','/')

	SELECT @intError = @@error
	IF @intError <> 0 GOTO Error_RollBack

	UPDATE 	M_社員 SET
		単価1 = 新単価1,
		単価2 = 新単価2,
		単価3 = 新単価3,
		単価4 = 新単価4,
		新単価1 = 0,
		新単価2 = 0,
		新単価3 = 0,
		新単価4 = 0,
		新単価開始日 = '9999/99/99',
		ﾕｰｻﾞID = @UserID,
		更新日付 = @varSysDate
	WHERE 
		企業CD = @KigyoCd
		AND 社員区分 BETWEEN (CASE WHEN @Kbn = 1 THEN 1 ELSE 0 END) AND (CASE WHEN @Kbn = 0 THEN 0 ELSE 2 END)
		AND 新単価開始日 <= REPLACE(CONVERT(varchar,dateadd (Day,1,@EndDay),120),'-','/')

	SELECT @intError = @@error
	IF @intError <> 0 GOTO Error_RollBack

COMMIT TRANSACTION		/* コミット */
RETURN 0

/* エラー時処理 */
Error_RollBack:
	ROLLBACK TRANSACTION	/* ロールバック */
	RETURN @ExecuteNo





GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

