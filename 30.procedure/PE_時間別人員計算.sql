SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP PROCEDURE PE_時間別人員計算
GO

CREATE PROCEDURE PE_時間別人員計算
	 @KigyoCd int					/* 企業CD */
	,@TenpoCd int					/* 店舗CD */
	,@DateFrom varchar(10)			/* 対象日付FROM */
	,@DateTo varchar(10)			/* 対象日付TO */
	,@UserID varchar(8)				/* ﾕｰｻﾞID */
	,@numCnt int		output		/* 処理件数(戻り値) */
AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PE_時間別人員計算
//  機能概要	: ｼﾌﾄ売上割合ﾌｧｲﾙから時間別人員を求める
//  引数		: 
//  戻り値		:
//  備考		:
//  更新履歴　	: 2001/12/27 Rev 1.0.0 by 山村
//  更新履歴　	: 2002/05/22 Rev 1.0.1 by 山村
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*		定義		*/
/*------------------*/

/* 共通変数 */
DECLARE @varSysDate		varchar(19)		/* ｼｽﾃﾑ日付 */
DECLARE @R_value		int				/* 戻り値 */
DECLARE @intError		int				/* ｴﾗｰｺｰﾄﾞ */
DECLARE @intKbn 		int				/* 必要人数区分 */
DECLARE @varLoopDate	varchar(10)		/* 日付 */
DECLARE @varchkDate		varchar(10)		/* 日付 */
DECLARE @intYoubiKbn 	int				/* 曜日区分 */


/*------------------*/
/*	 	処理		*/
/*------------------*/

	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')			/* SYSTEM日付取得 */

BEGIN TRANSACTION	/* トランザクション */

	DELETE FROM E_人員配置監視F
	WHERE 	E_人員配置監視F.企業CD = @KigyoCd 
		AND E_人員配置監視F.店舗CD = @TenpoCd
	IF @@error <> 0 GOTO Error_RollBack

	INSERT INTO E_人員配置監視F(
			企業CD,店舗CD,作成対象日付From,作成対象日付To,実行結果,ﾕｰｻﾞID,更新日付)
		  VALUES(
			@KigyoCd,@TenpoCd,@DateFrom,@DateTo,1,@UserID,@varSysDate)
	IF @@error <> 0 GOTO Error_RollBack

COMMIT TRANSACTION		/* コミット */

BEGIN TRANSACTION	/* トランザクション */

	DELETE FROM E_日別時間別人員F
	WHERE 	E_日別時間別人員F.企業CD = @KigyoCd 
		AND E_日別時間別人員F.店舗CD = @TenpoCd
		AND E_日別時間別人員F.年月日 BETWEEN @DateFrom AND @DateTo
	IF @@error <> 0 GOTO Error_RollBack

	SELECT @intKbn=必要人数区分 FROM M_ｼﾌﾄ基本 WHERE 企業CD = @KigyoCd 

	SET @numCnt = 0

	IF @intKbn = 0 
		BEGIN
			INSERT INTO E_日別時間別人員F(
						企業CD,
						店舗CD,
						部署CD,
						年月日,
						時間,
						分,
						人数,
						客数,
						金額,
						ﾕｰｻﾞID,
						更新日付)
				SELECT 	予算.企業CD,
						予算.店舗CD,
						予算.部署CD,
						予算.売上日,
					  	ROUND(ずれ時間,0,1) AS 時間,
					  	(ずれ時間-ROUND(ずれ時間,0,1))*60 AS 分,
					  	CASE WHEN ROUND(CASE WHEN 生産性=0 THEN 0 ELSE (予算.予算*WK_ｼﾌﾄ売上割合F.構成比/生産性)+0.4 END,0)<
							CASE WHEN E_曜日別時間別最少人員F.必要人数 IS NULL THEN 0 ELSE E_曜日別時間別最少人員F.必要人数 END
						THEN E_曜日別時間別最少人員F.必要人数
						ELSE ROUND(CASE WHEN 生産性=0 THEN 0 ELSE (予算.予算*WK_ｼﾌﾄ売上割合F.構成比/生産性)+0.4 END,0) END AS 人員,
						ROUND(予算.客数*客数構成比,0),
						ROUND(予算.金額*金額構成比,0),
						@UserID,
						@varSysDate
				FROM  	(SELECT A_日別売上予算F.企業CD,店舗CD,部署CD,売上日,年月日,
								CASE WHEN M_祝祭日.年月日 IS NULL THEN DATEPART(weekday,売上日) ELSE 1 END AS 曜日,
								CASE WHEN M_部署.標準生産性=0 THEN 客数 ELSE 金額 END AS 予算,
								客数,金額 
						 FROM A_日別売上予算F 
						 INNER JOIN M_部署 ON A_日別売上予算F.企業CD=M_部署.企業CD 
						 LEFT JOIN M_祝祭日 ON 売上日=年月日) 予算 
				INNER JOIN 
						(SELECT E_ｼﾌﾄ売上割合F.企業CD,E_ｼﾌﾄ売上割合F.店舗CD,部署CD,時間,分,曜日,
								CASE WHEN M_部署.標準生産性=0 THEN 
									CASE WHEN M_ｼﾌﾄ基本.出力時間区分=0 THEN S客数構成比 ELSE O客数構成比 END 
								ELSE
									CASE WHEN M_ｼﾌﾄ基本.出力時間区分=0 THEN S金額構成比 ELSE O金額構成比 END
								END AS 構成比,
								CASE WHEN 標準生産性=0 THEN 標準接客数 ELSE 標準生産性 END AS 生産性,
								CASE WHEN (E_ｼﾌﾄ売上割合F.時間+E_ｼﾌﾄ売上割合F.分/60 + CASE WHEN 調整方向=1 THEN 調整時間 ELSE (-1)*調整時間 END)<0 
									 THEN (E_ｼﾌﾄ売上割合F.時間+E_ｼﾌﾄ売上割合F.分/60 + CASE WHEN 調整方向=1 THEN 調整時間 ELSE (-1)*調整時間 END)+24
									 ELSE CASE WHEN (E_ｼﾌﾄ売上割合F.時間+E_ｼﾌﾄ売上割合F.分/60 + CASE WHEN 調整方向=1 THEN 調整時間 ELSE (-1)*調整時間 END)>=24 
											   THEN (E_ｼﾌﾄ売上割合F.時間+E_ｼﾌﾄ売上割合F.分/60 + CASE WHEN 調整方向=1 THEN 調整時間 ELSE (-1)*調整時間 END)-24
											   ELSE (E_ｼﾌﾄ売上割合F.時間+E_ｼﾌﾄ売上割合F.分/60 + CASE WHEN 調整方向=1 THEN 調整時間 ELSE (-1)*調整時間 END) END
								END AS ずれ時間,
								CASE WHEN M_ｼﾌﾄ基本.出力時間区分=0 THEN S客数構成比 ELSE O客数構成比 END AS 客数構成比,
								CASE WHEN M_ｼﾌﾄ基本.出力時間区分=0 THEN S金額構成比 ELSE O金額構成比 END AS 金額構成比
						 FROM E_ｼﾌﾄ売上割合F INNER JOIN M_ｼﾌﾄ基本 ON E_ｼﾌﾄ売上割合F.企業CD=M_ｼﾌﾄ基本.企業CD
						 INNER JOIN M_部署 ON E_ｼﾌﾄ売上割合F.企業CD=M_部署.企業CD) WK_ｼﾌﾄ売上割合F 
			   	ON WK_ｼﾌﾄ売上割合F.企業CD=予算.企業CD AND WK_ｼﾌﾄ売上割合F.店舗CD=予算.店舗CD  
			   	AND WK_ｼﾌﾄ売上割合F.曜日=予算.曜日 and WK_ｼﾌﾄ売上割合F.部署CD=予算.部署CD
				INNER JOIN M_部署 ON 予算.企業CD=M_部署.企業CD AND 予算.部署CD=M_部署.部署CD
				LEFT JOIN E_曜日別時間別最少人員F
			   	ON E_曜日別時間別最少人員F.企業CD=WK_ｼﾌﾄ売上割合F.企業CD AND E_曜日別時間別最少人員F.店舗CD=WK_ｼﾌﾄ売上割合F.店舗CD  
			   	AND E_曜日別時間別最少人員F.曜日=WK_ｼﾌﾄ売上割合F.曜日 AND E_曜日別時間別最少人員F.部署CD=WK_ｼﾌﾄ売上割合F.部署CD
			   	AND E_曜日別時間別最少人員F.時間=ROUND(WK_ｼﾌﾄ売上割合F.ずれ時間,0,1) AND E_曜日別時間別最少人員F.分=(WK_ｼﾌﾄ売上割合F.ずれ時間-ROUND(WK_ｼﾌﾄ売上割合F.ずれ時間,0,1))*60
				WHERE 	予算.企業CD = @KigyoCd 
					AND 予算.店舗CD = @TenpoCd
					AND 予算.売上日 BETWEEN @DateFrom AND @DateTo

				SELECT @intError = @@error,@numCnt = @@rowcount + @numCnt
				IF @intError <> 0 GOTO Error_RollBack

				SET @varLoopDate = @DateFrom
				WHILE @varLoopDate <= @DateTo
				BEGIN
					SET @varchkDate = NULL
					SELECT @varchkDate=年月日 FROM M_祝祭日 WHERE 年月日 = @varLoopDate 
					IF @varchkDate IS NULL
						SET @intYoubiKbn = DATEPART(weekday,@varLoopDate)
					ELSE
						SET @intYoubiKbn = 1

					UPDATE E_日別時間別人員F SET
							人数 = E_曜日別時間別最少人員F.必要人数
					FROM E_日別時間別人員F
				 	LEFT JOIN E_曜日別時間別最少人員F 
					ON 	E_曜日別時間別最少人員F.企業CD=E_日別時間別人員F.企業CD
					AND	E_曜日別時間別最少人員F.店舗CD=E_日別時間別人員F.店舗CD
					AND	E_曜日別時間別最少人員F.部署CD=E_日別時間別人員F.部署CD
					AND	E_曜日別時間別最少人員F.時間=E_日別時間別人員F.時間
					AND	E_曜日別時間別最少人員F.分=E_日別時間別人員F.分
					AND E_日別時間別人員F.年月日=@varLoopDate
					WHERE E_曜日別時間別最少人員F.企業CD = @KigyoCd AND E_曜日別時間別最少人員F.店舗CD = @TenpoCd
					AND E_曜日別時間別最少人員F.曜日 = @intYoubiKbn AND Not E_曜日別時間別最少人員F.企業CD IS NULL
					AND E_曜日別時間別最少人員F.必要人数 > E_日別時間別人員F.人数
					
					SELECT @intError = @@error,@numCnt = @@rowcount + @numCnt
					IF @intError <> 0 GOTO Error_RollBack

					SET @varLoopDate = LEFT(REPLACE(CONVERT(varchar,DATEADD(d,1,@varLoopDate),120),'-','/'),10)
				END
			END

	ELSE
		BEGIN
		IF @intKbn = 1
			BEGIN
				INSERT INTO E_日別時間別人員F(
							企業CD,
							店舗CD,
							部署CD,
							年月日,
							時間,
							分,
							人数,
							客数,
							金額,
							ﾕｰｻﾞID,
							更新日付)
					SELECT 	予算.企業CD,
							予算.店舗CD,
							予算.部署CD,
							予算.売上日,
						  	WK_曜日別時間人員F.時間,
						  	WK_曜日別時間人員F.分,
						  	CASE WHEN WK_曜日別時間人員F.平均売上金額 = 0 THEN 0
								ELSE ROUND(予算.予算/WK_曜日別時間人員F.平均売上金額*WK_曜日別時間人員F.人数+0.4,0) END AS 人員,
							CASE WHEN 客数構成比 IS NULL THEN 0 ELSE ROUND(予算.客数*客数構成比,0) END,
							CASE WHEN 金額構成比 IS NULL THEN 0 ELSE ROUND(予算.金額*金額構成比,0) END,
							@UserID,
							@varSysDate
					FROM  	(SELECT E_曜日別時間別人員F.企業CD,店舗CD,部署CD,曜日,時間,
							 CASE WHEN 分析時間単位 = 0 THEN 0 ELSE 分 END AS 分,
							 SUM(必要人数)/(CASE WHEN 分析時間単位=0 THEN 2 ELSE 1 END) AS 人数,
							 平均売上金額
							 FROM E_曜日別時間別人員F 
							 INNER JOIN M_ｼﾌﾄ基本 ON E_曜日別時間別人員F.企業CD = M_ｼﾌﾄ基本.企業CD 
							 WHERE 分 IN (0,30)
							 GROUP BY E_曜日別時間別人員F.企業CD,店舗CD,部署CD,曜日,時間,CASE WHEN 分析時間単位 = 0 THEN 0 ELSE 分 END,分析時間単位,平均売上金額) WK_曜日別時間人員F
					INNER JOIN
							(SELECT A_日別売上予算F.企業CD,店舗CD,部署CD,売上日,年月日,
									CASE WHEN M_祝祭日.年月日 IS NULL THEN DATEPART(weekday,売上日) ELSE 1 END AS 曜日,
									CASE WHEN M_部署.標準生産性=0 THEN 客数 ELSE 金額 END AS 予算,
									客数,金額 
							 FROM A_日別売上予算F 
							 INNER JOIN M_部署 ON A_日別売上予算F.企業CD=M_部署.企業CD 
							 LEFT JOIN M_祝祭日 ON 売上日=年月日) 予算 
					ON WK_曜日別時間人員F.企業CD=予算.企業CD AND WK_曜日別時間人員F.曜日=予算.曜日 
					AND WK_曜日別時間人員F.部署CD=予算.部署CD  AND WK_曜日別時間人員F.店舗CD=予算.店舗CD
					LEFT JOIN 
							(SELECT E_ｼﾌﾄ売上割合F.企業CD,E_ｼﾌﾄ売上割合F.店舗CD,部署CD,時間,分,曜日,
									CASE WHEN M_ｼﾌﾄ基本.出力時間区分=0 THEN S客数構成比 ELSE O客数構成比 END AS 客数構成比,
									CASE WHEN M_ｼﾌﾄ基本.出力時間区分=0 THEN S金額構成比 ELSE O金額構成比 END AS 金額構成比
							 FROM E_ｼﾌﾄ売上割合F INNER JOIN M_ｼﾌﾄ基本 ON E_ｼﾌﾄ売上割合F.企業CD=M_ｼﾌﾄ基本.企業CD
							 INNER JOIN M_部署 ON E_ｼﾌﾄ売上割合F.企業CD=M_部署.企業CD) WK_ｼﾌﾄ売上割合F 
				   	ON WK_ｼﾌﾄ売上割合F.企業CD=WK_曜日別時間人員F.企業CD AND WK_ｼﾌﾄ売上割合F.店舗CD=WK_曜日別時間人員F.店舗CD  
				   	AND WK_ｼﾌﾄ売上割合F.曜日=WK_曜日別時間人員F.曜日 and WK_ｼﾌﾄ売上割合F.部署CD=WK_曜日別時間人員F.部署CD
				   	AND WK_ｼﾌﾄ売上割合F.時間=WK_曜日別時間人員F.時間 and WK_ｼﾌﾄ売上割合F.分=WK_曜日別時間人員F.分
					INNER JOIN M_部署 ON WK_曜日別時間人員F.企業CD=M_部署.企業CD AND WK_曜日別時間人員F.部署CD=M_部署.部署CD
						 
					WHERE 	予算.企業CD = @KigyoCd 
						AND 予算.店舗CD = @TenpoCd
						AND 予算.売上日 BETWEEN @DateFrom AND @DateTo

				SELECT @intError = @@error,@numCnt = @@rowcount + @numCnt
				IF @intError <> 0 GOTO Error_RollBack

				SET @varLoopDate = @DateFrom
				WHILE @varLoopDate <= @DateTo
				BEGIN
					SET @varchkDate = NULL
					SELECT @varchkDate=年月日 FROM M_祝祭日 WHERE 年月日 = @varLoopDate 
					IF @varchkDate IS NULL
						SET @intYoubiKbn = DATEPART(weekday,@varLoopDate)
					ELSE
						SET @intYoubiKbn = 1

					UPDATE E_日別時間別人員F SET
							人数 = E_曜日別時間別最少人員F.必要人数
					FROM E_日別時間別人員F
				 	LEFT JOIN E_曜日別時間別最少人員F 
					ON 	E_曜日別時間別最少人員F.企業CD=E_日別時間別人員F.企業CD
					AND	E_曜日別時間別最少人員F.店舗CD=E_日別時間別人員F.店舗CD
					AND	E_曜日別時間別最少人員F.部署CD=E_日別時間別人員F.部署CD
					AND	E_曜日別時間別最少人員F.時間=E_日別時間別人員F.時間
					AND	E_曜日別時間別最少人員F.分=E_日別時間別人員F.分
					AND E_日別時間別人員F.年月日=@varLoopDate
					WHERE E_曜日別時間別最少人員F.企業CD = @KigyoCd AND E_曜日別時間別最少人員F.店舗CD = @TenpoCd
					AND E_曜日別時間別最少人員F.曜日 = @intYoubiKbn AND Not E_曜日別時間別最少人員F.企業CD IS NULL
					AND E_曜日別時間別最少人員F.必要人数 > E_日別時間別人員F.人数
					
					SELECT @intError = @@error,@numCnt = @@rowcount + @numCnt
					IF @intError <> 0 GOTO Error_RollBack

					SET @varLoopDate = LEFT(REPLACE(CONVERT(varchar,DATEADD(d,1,@varLoopDate),120),'-','/'),10)
				END
			END
		ELSE
			BEGIN
				SET @varLoopDate = @DateFrom
				WHILE @varLoopDate <= @DateTo
				BEGIN
					SET @varchkDate = NULL
					SELECT @varchkDate=年月日 FROM M_祝祭日 WHERE 年月日 = @varLoopDate 
					IF @varchkDate IS NULL
						SET @intYoubiKbn = DATEPART(weekday,@varLoopDate)
					ELSE
						SET @intYoubiKbn = 1
					INSERT INTO E_日別時間別人員F(
								企業CD,
								店舗CD,
								部署CD,
								年月日,
								時間,
								分,
								人数,
								客数,
								金額,
								ﾕｰｻﾞID,
								更新日付)
						SELECT 	WK_曜日別時間人員F.企業CD,
								WK_曜日別時間人員F.店舗CD,
								WK_曜日別時間人員F.部署CD,
								@varLoopDate,
							  	WK_曜日別時間人員F.時間,
							  	WK_曜日別時間人員F.分,
							  	WK_曜日別時間人員F.人数,
								CASE WHEN 客数構成比 IS NULL OR 予算.客数 IS NULL THEN 0 ELSE ROUND(予算.客数*客数構成比,0) END,
								CASE WHEN 金額構成比 IS NULL OR 予算.金額 IS NULL THEN 0 ELSE ROUND(予算.金額*金額構成比,0) END,
								@UserID,
								@varSysDate
						FROM  	(SELECT E_曜日別時間別確定人員F.企業CD,店舗CD,部署CD,曜日,時間,
								 CASE WHEN 分析時間単位 = 0 THEN 0 ELSE 分 END AS 分,
								 SUM(必要人数)/(CASE WHEN 分析時間単位=0 THEN 2 ELSE 1 END) AS 人数
								 FROM E_曜日別時間別確定人員F 
								 INNER JOIN M_ｼﾌﾄ基本 ON E_曜日別時間別確定人員F.企業CD = M_ｼﾌﾄ基本.企業CD 
								 WHERE 分 IN (0,30)
								 AND 曜日 = @intYoubiKbn
								 GROUP BY E_曜日別時間別確定人員F.企業CD,店舗CD,部署CD,曜日,時間,CASE WHEN 分析時間単位 = 0 THEN 0 ELSE 分 END,分析時間単位) WK_曜日別時間人員F
						LEFT JOIN
								(SELECT A_日別売上予算F.企業CD,店舗CD,部署CD,売上日,年月日,
										CASE WHEN M_祝祭日.年月日 IS NULL THEN DATEPART(weekday,売上日) ELSE 1 END AS 曜日,
										CASE WHEN M_部署.標準生産性=0 THEN 客数 ELSE 金額 END AS 予算,
										客数,金額 
								 FROM A_日別売上予算F 
								 INNER JOIN M_部署 ON A_日別売上予算F.企業CD=M_部署.企業CD 
								 LEFT JOIN M_祝祭日 ON 売上日=年月日
								 WHERE 売上日 = @varLoopDate) 予算 
						ON WK_曜日別時間人員F.企業CD=予算.企業CD AND WK_曜日別時間人員F.曜日=予算.曜日 
						AND WK_曜日別時間人員F.部署CD=予算.部署CD  AND WK_曜日別時間人員F.店舗CD=予算.店舗CD
						LEFT JOIN 
								(SELECT E_ｼﾌﾄ売上割合F.企業CD,E_ｼﾌﾄ売上割合F.店舗CD,部署CD,時間,分,曜日,
										CASE WHEN M_ｼﾌﾄ基本.出力時間区分=0 THEN S客数構成比 ELSE O客数構成比 END AS 客数構成比,
										CASE WHEN M_ｼﾌﾄ基本.出力時間区分=0 THEN S金額構成比 ELSE O金額構成比 END AS 金額構成比
								 FROM E_ｼﾌﾄ売上割合F INNER JOIN M_ｼﾌﾄ基本 ON E_ｼﾌﾄ売上割合F.企業CD=M_ｼﾌﾄ基本.企業CD
								 INNER JOIN M_部署 ON E_ｼﾌﾄ売上割合F.企業CD=M_部署.企業CD) WK_ｼﾌﾄ売上割合F 
					   	ON WK_ｼﾌﾄ売上割合F.企業CD=WK_曜日別時間人員F.企業CD AND WK_ｼﾌﾄ売上割合F.店舗CD=WK_曜日別時間人員F.店舗CD  
					   	AND WK_ｼﾌﾄ売上割合F.曜日=WK_曜日別時間人員F.曜日 and WK_ｼﾌﾄ売上割合F.部署CD=WK_曜日別時間人員F.部署CD
					   	AND WK_ｼﾌﾄ売上割合F.時間=WK_曜日別時間人員F.時間 and WK_ｼﾌﾄ売上割合F.分=WK_曜日別時間人員F.分
						INNER JOIN M_部署 ON WK_曜日別時間人員F.企業CD=M_部署.企業CD AND WK_曜日別時間人員F.部署CD=M_部署.部署CD
							 
						WHERE 	WK_曜日別時間人員F.企業CD = @KigyoCd 
							AND WK_曜日別時間人員F.店舗CD = @TenpoCd

					SELECT @intError = @@error,@numCnt = @@rowcount + @numCnt
					IF @intError <> 0 GOTO Error_RollBack

					SET @varLoopDate = LEFT(REPLACE(CONVERT(varchar,DATEADD(d,1,@varLoopDate),120),'-','/'),10)
				END
			END			
		END

	
COMMIT TRANSACTION		/* コミット */


	IF @numCnt=0
	BEGIN
		BEGIN TRANSACTION	/* トランザクション */
		UPDATE E_人員配置監視F SET 
				実行結果=2
		WHERE 	E_人員配置監視F.企業CD = @KigyoCd 
			AND E_人員配置監視F.店舗CD = @TenpoCd
		IF @intError <> 0 GOTO Error_RollBack
		COMMIT TRANSACTION		/* コミット */
	END


RETURN 0

/* エラー時処理 */
Error_RollBack:
	ROLLBACK TRANSACTION	/* ロールバック */

	RETURN 99

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

