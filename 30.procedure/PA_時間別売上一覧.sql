if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_時間別売上一覧]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_時間別売上一覧]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO






CREATE   PROCEDURE PA_時間別売上一覧
	 @varSessionID varchar(20)			/* ｾｯｼｮﾝID */
	,@varSysDate varchar(19)			/* 作成日時 */
	,@intKigyoCd int				/* 企業ｺｰﾄﾞ */
	,@intSeisan int				/* 清算ﾌﾗｸﾞ */
	,@varMeisaiDataTenpo varchar(2000)		/* 店舗ﾃﾞｰﾀ */
	,@intTenpoCnt int				/* 店舗ｶｳﾝﾄ */
	,@varMeisaiDataJikan varchar(1500)	/* 時間帯ﾃﾞｰﾀ */
	,@intJikantaiCount int			/* 時間帯ｶｳﾝﾄ */
	,@varUriageFrom varchar(10)		/* 売上日From */
	,@varUriageTo varchar(10)			/* 売上日To */
	,@intGoukei int				/* 合計ﾌﾗｸﾞ */
	,@intSitei int					/* 対象日付設定 */
AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PA_時間別売上一覧
//  版数		: 001
//  機能概要	: WK_営業報告時間にデータ更新
//  引数		: 
//  戻り値		:
//  備考		:
//  更新履歴　	: 2001/08/20 Rev 1.0.0 by Hayashida.
//  更新履歴　	: 2001/10/12 Rev 1.1.0 by Otani.
//  更新履歴　	: 2002/04/23 Rev 1.2.0 by Miyagi.
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

/*--------------------
	    定義       	     
--------------------*/

DECLARE @numChkCd	 	 	numeric(8,0)				/* 存在チェック用 */
DECLARE @varChkJikan	 	 	varchar(4)				/* 時間格納用 */
DECLARE @numJikan	 	 	numeric(8,0)				/* 時間格納用 */
DECLARE @numFun		 	 	numeric(8,0)				/* 分格納用 */
DECLARE @numTenpoCd	 	 	numeric(8,0)				/* 店舗ｺｰﾄﾞ */
DECLARE @numStart	        		int					/* カウンター */
DECLARE @numTenpoCnt	        		int					/* 店舗用カウンター */

DECLARE @numKyakusuO 	 		numeric(8,0)				/* 客数オーダー */
DECLARE @numKingakuO	 	 	numeric(8,0)				/* 金額オーダー */
DECLARE @numKyakusuS 	 		numeric(8,0)				/* 客数清算 */
DECLARE @numKingakuS	 	 	numeric(8,0)				/* 金額清算 */
DECLARE @numKumisuO	 		numeric(8,0)				/* 組数オーダー */
DECLARE @numKumisuS	 		numeric(8,0)				/* 組数清算 */
DECLARE @numKyakusuORui 		numeric(8,0)				/* 客数オーダー累計*/
DECLARE @numKingakuORui		numeric(8,0)				/* 金額オーダー累計 */
DECLARE @numKyakusuSRui 		numeric(8,0)				/* 客数清算累計*/
DECLARE @numKingakuSRui	 	numeric(8,0)				/* 金額清算累計*/
DECLARE @numKyakusu	 	 	numeric(8,0)				/* 客数 */
DECLARE @numKingaku	 	 	numeric(8,0)				/* 金額 */
DECLARE @numKyakutan	 		numeric(8,0)				/* 客単価 */
DECLARE @numKumisu	 		numeric(8,0)				/* 組数 */
DECLARE @numKumitan	 		numeric(8,0)				/* 組単価 */
DECLARE @numTenko	 		numeric(1,0)				/* 天候 */
DECLARE @numJinkenhi	 	 	money					/* 人件費 */
DECLARE @numHasusyori	 	 	int					/* 端数処理区分 */
--カーソル用--
DECLARE @intSyuturyoku 			numeric(2,0)				/* 出力順 */
DECLARE @intKaishi 				numeric(2,0)				/* 開始時間 */
DECLARE @intSyuryo 			numeric(2,0)				/* 終了時間 */
DECLARE @intKaishiFun			numeric(2,0)				/* 開始分 */
DECLARE @intSyuryoFun 			numeric(2,0)				/* 終了分 */
DECLARE @varJikanNM 			varchar(50)				/* 時間帯名称 */

--日またがり用--
DECLARE @numCntTimeF 	 		numeric(10,0)				/* カウント時間開始 */
DECLARE @numCntTimeT	 		numeric(10,0)				/* カウント時間終了 */

--時間帯カウント用--
--DECLARE @numCntJikan	 		numeric(10,0)				/* カウント時間 */
--DECLARE @numCntFun	 		numeric(10,0)				/* カウント分 */
DECLARE @varTime		 		varchar(4)				/* 時間帯文字列 */
DECLARE @varTimeT		 	varchar(4)				/* 時間帯文字列 */
--更新データチェック用--
DECLARE @numKensu	        		int					/* 更新件数 */

SET NOCOUNT ON									/* コメントを表示させない */


/*--------------------------------------------------------------------------------
	ﾒｲﾝ：時間帯ﾃﾞｰﾀを登録する
---------------------------------------------------------------------------------*/

/*-------------------------------
   出力順にﾜｰｸﾌｧｲﾙに更新
   時間ごとにﾜｰｸﾌｧｲﾙに登録する
-------------------------------*/

SET @numTenpoCnt=0

SELECT @numHasusyori=金額計算端数
FROM M_勤怠基本
WHERE 企業CD = @intKigyoCd

BEGIN TRANSACTION	
/* トランザクション */	

WHILE (@numTenpoCnt<@intTenpoCnt)
	BEGIN

	SET @numStart =0
	SET @numTenpoCd= CONVERT(numeric,SUBSTRING(@varMeisaiDataTenpo,@numTenpoCnt*4+1,4)) 

	--------------------------------------
	--  対象日付が一日のときのみ天候を抽出する
	--------------------------------------	
	SET @numTenko=0

	IF @varUriageFrom = @varUriageTo
		BEGIN

			SELECT @numTenko = 天候
			FROM A_日別売上F
			WHERE A_日別売上F.企業CD=@intKigyoCd AND
				 A_日別売上F.店舗CD=@numTenpoCd AND
				 A_日別売上F.売上日=@varUriageFrom

		END

	WHILE (@numStart <@intJikantaiCount)
		BEGIN

		SET @varChkJikan= SUBSTRING(@varMeisaiDataJikan,@numStart*4+1,4) 

		SET @numJikan =CONVERT(numeric,left(@varChkJikan,2))
		SET @numFun = CONVERT(numeric,right(@varChkJikan,2))

		/* データ存在チェック */
		SET @numChkCd=Null
		SET @numKyakusuO=0
		SET @numKingakuO=0
		SET @numKumisuO=0
		SET @numKyakusuS=0
		SET @numKingakuS=0
		SET @numKumisuS=0

		IF @intSitei = 3
			BEGIN
			/* 日別 */

				------------------
				--  客数・金額
				------------------
	--			SET @numKyakusuO=0
	--			SET @numKingakuO=0
	--			SET @numKyakusuS=0
	--			SET @numKingakuS=0
	
				SELECT @numChkCd=A_日別時間売上F.店舗CD,
					  @numKyakusuO = Sum(O客数),
				            @numKingakuO = Sum(O金額),
					  @numKumisuO= Sum(O組数),
					  @numKyakusuS = Sum(S客数),
				            @numKingakuS = Sum(S金額),
					  @numKumisuS= Sum(S組数),
					  @numJinkenhi=人件費

				FROM 
					(SELECT * FROM A_日別時間売上F
					WHERE 企業CD=@intKigyoCd AND
					 店舗CD=@numTenpoCd AND
					 売上日>=@varUriageFrom AND
					 売上日<=@varUriageTo AND
					 時間=@numJikan AND
					 分=@numFun) AS A_日別時間売上F
				left join
			                	(select 店舗CD,Sum(人件費) as 人件費
				      	from B_日別時間別人件費 
			                	where 企業CD =@intKigyoCd 
				      	AND 店舗CD=@numTenpoCd
				      	AND 売上日>=@varUriageFrom 
				      	AND 売上日<=@varUriageTo 
				      	AND 時間=@numJikan
				      	AND 分=@numFun
				      	group by 店舗CD
			                	) as B_日別時間別人件費 on 
		                    A_日別時間売上F.店舗CD = B_日別時間別人件費.店舗CD
				GROUP BY A_日別時間売上F.店舗CD,人件費
	
			END
		ELSE IF  @intSitei = 2
			BEGIN
			/* 月別 */		

				------------------
				--  客数・金額
				------------------

	
				SELECT @numChkCd=A_月別時間売上F.店舗CD,
					  @numKyakusuO = Sum(O客数),
				            @numKingakuO = Sum(O金額),
					  @numKumisuO= Sum(O組数),
					  @numKyakusuS = Sum(S客数),
				            @numKingakuS = Sum(S金額),
					  @numKumisuS= Sum(S組数),
					  @numJinkenhi=人件費
				FROM (SELECT * FROM A_月別時間売上F
					WHERE 企業CD=@intKigyoCd AND
					 店舗CD=@numTenpoCd AND
					 売上年月>=Left(@varUriageFrom,7) AND
					 売上年月<=Left(@varUriageTo,7) AND
					 時間=@numJikan AND
					 分=@numFun) AS A_月別時間売上F
				left join
			                	(select 店舗CD,Sum(人件費) as 人件費
				      	from B_月別時間別人件費 
			                	where 企業CD =@intKigyoCd 
				      	AND 店舗CD=@numTenpoCd
				      	AND 売上年月>=Left(@varUriageFrom,7) 
				      	AND 売上年月<=Left(@varUriageTo,7) 
				      	AND 時間=@numJikan
				      	AND 分=@numFun
			                	group by 店舗CD
				      	) as B_月別時間別人件費 on 
		                    A_月別時間売上F.店舗CD = B_月別時間別人件費.店舗CD
				GROUP BY A_月別時間売上F.店舗CD,人件費		
			END
		ELSE
			BEGIN
			/* 年別 */		

				------------------
				--  客数・金額
				------------------
			/*	SET @numKyakusuO=0
				SET @numKingakuO=0
				SET @numKyakusuS=0
				SET @numKingakuS=0 */
	
				SELECT @numChkCd=A_月別時間売上F.店舗CD,
					  @numKyakusuO = Sum(O客数),
				            @numKingakuO = Sum(O金額),
					  @numKumisuO= Sum(O組数),
					  @numKyakusuS = Sum(S客数),
				            @numKingakuS = Sum(S金額),
					  @numKumisuS= Sum(S組数),
					  @numJinkenhi=人件費
				FROM (SELECT * FROM A_月別時間売上F
					WHERE 企業CD=@intKigyoCd AND
					 店舗CD=@numTenpoCd AND
					 売上年度>=Left(@varUriageFrom,4) AND
					 売上年度<=Left(@varUriageTo,4) AND
					 時間=@numJikan AND
					 分=@numFun) AS A_月別時間売上F
				left join
			                (select 店舗CD,Sum(人件費) as 人件費
				      from B_月別時間別人件費 
			                where 企業CD =@intKigyoCd 
				      AND 店舗CD=@numTenpoCd
				      AND 売上年度>=Left(@varUriageFrom,4) 
				      AND 売上年度<=Left(@varUriageTo,4) 
				      AND 時間=@numJikan
				      AND 分=@numFun
				      group by 店舗CD
			                ) as B_月別時間別人件費 on 
		                    A_月別時間売上F.店舗CD = B_月別時間別人件費.店舗CD
				GROUP BY A_月別時間売上F.店舗CD,人件費
		
			END

		/*データがあった場合*/
		IF @numChkCd IS Not Null
			BEGIN
			
			SET @numKyakutan=
			CASE 
				WHEN @numKingaku=0 OR @numKingaku IS NULL THEN 0
				ELSE 
					@numKingaku/@numKyakusu
			END
		
			/* オーダー時間・清算時間 */
			IF @intSeisan=1
				BEGIN

					SET @numKumisu=
					CASE 
					WHEN @numKumisuO=0 OR @numKumisuO IS NULL THEN 0
					ELSE  @numKumisuO
					END

					SET @numKyakusu=
					CASE 
					WHEN @numKyakusuO=0 OR @numKyakusuO IS NULL THEN 0
					ELSE  @numKyakusuO
					END

					SET @numKingaku=
					CASE 
					WHEN @numKingakuO=0 OR @numKingakuO IS NULL THEN 0
					ELSE  @numKingakuO
					END	
				END
			ELSE
				BEGIN

					SET @numKumisu=
					CASE 
					WHEN @numKumisuS=0 OR @numKumisuS IS NULL THEN 0
					ELSE  @numKumisuS
					END

					SET @numKyakusu=
					CASE 
					WHEN @numKyakusuS=0 OR @numKyakusuS IS NULL THEN 0
					ELSE  @numKyakusuS
					END
	
					SET @numKingaku=
					CASE 
					WHEN @numKingakuS=0 OR @numKingakuS IS NULL THEN 0
					ELSE  @numKingakuS
					END	
	
			END
			/*端数処理 02/04/26 MIYAGI*/
			IF @numHasusyori = 0
				BEGIN
					SET @numJinkenhi=CEILING(@numJinkenhi)
				END
			ELSE
				BEGIN
					IF @numHasusyori=1
						BEGIN
							SET @numJinkenhi=FLOOR(@numJinkenhi)
						END
					ELSE
						BEGIN
							SET @numJinkenhi=ROUND(@numJinkenhi,0)
						END
				END
			SET @numJinkenhi=
			CASE 
			WHEN @numJinkenhi=0 OR @numJinkenhi IS NULL THEN 0
			ELSE  @numJinkenhi
			END	
			/* 客単価 */
			SET @numKyakutan=
			CASE 
			WHEN @numKyakusu=0 OR @numKyakusu IS NULL THEN 0
			ELSE 
			@numKingaku/@numKyakusu
			END


			/* 組単価 */
			SET @numKumitan=
			CASE 
			WHEN @numKumisu=0 OR @numKumisu IS NULL THEN 0
			ELSE  @numKingaku/@numKumisu
			END


	
			/*----------------------
			   	ﾜｰｸﾌｧｲﾙに更新
			----------------------*/
			INSERT INTO WA_営業報告時間
					 (SESSIONID,
					 作成日時,
					 企業CD,
					 店舗CD,
					 天候,
					 時間出力順,
					 時間帯出力順,
					 時間名称,
					 時間帯名称,
					 組数,
					 組単価,
					 金額客数,
					 金額売上,
					 金額客単価,		
					 累計客数,
					 累計売上,
					 累計客単価,
					 人件費)
					 VALUES
					 (@varSessionID,
					  @varSysDate,
					  @intKigyoCd,
					  @numTenpoCd,
					  @numTenko,
					  @numStart,
					  0,
					  @varChkJikan,
					  Null,
					  @numKumisu,
					  @numKumitan,
					  @numKyakusu,
					  @numKingaku,
					  @numKyakutan,
					  0,
					  0,
					  0,
					  @numJinkenhi)
	
			IF @@error <> 0 GOTO Error_RollBack

			END

		SET @numStart=@numStart+1
	
	END		
	
	SET @numTenpoCnt=@numTenpoCnt+1

END

COMMIT TRANSACTION		/* コミット */


/*-------------------------------------
    M_時間帯を読み込む
    WK_営業報告時間に時間帯ごとに更新する
---------------------------------------*/

BEGIN TRANSACTION	/* トランザクション */

DECLARE main_cursor CURSOR FOR

	SELECT 
		出力順, 
		開始時間, 
		終了時間,
		開始分, 
		終了分,
		時間帯名称
	FROM M_時間帯
	WHERE 企業CD=@intKigyoCd 

/* カーソルオープン */
OPEN main_cursor

FETCH NEXT FROM main_cursor

INTO  
@intSyuturyoku,
@intKaishi,
@intSyuryo,
@intKaishiFun,
@intSyuryoFun,
@varJikanNM


/* カーソルステータスが0になるまで */
WHILE @@FETCH_STATUS=0

BEGIN
	/* 開始時間セット
	SET @numCntTimeF=CONVERT(numeric,CAST(@intKaishi AS varchar(2))+CAST(@intKaishiFun AS varchar(2))) */
	/* 終了時間セット 
	SET @numCntTimeT=CONVERT(numeric,CAST(@intSyuryo AS varchar(2))+CAST(@intSyuryoFun AS varchar(2)))*/
	
	SET @varTime=CONVERT(varchar,RIGHT('00'+CAST(@intKaishi AS varchar(2)),2)+RIGHT('00'+CAST(@intKaishiFun AS varchar(2)),2))
	SET @varTimeT=CONVERT(varchar,RIGHT('00'+CAST(@intSyuryo AS varchar(2)),2)+RIGHT('00'+CAST(@intSyuryoFun AS varchar(2)),2))

	/* 開始時間のほうが終了時間より大きい場合は、2400をプラス */
	IF @varTime>@varTimeT
		BEGIN

	
			/* 時間帯を更新する */
			UPDATE WA_営業報告時間 SET
					  時間帯出力順=@intSyuturyoku
					 ,時間帯名称=CAST(@intKaishi AS VARCHAR(2)) + ':' + RIGHT('00'+CAST(@intKaishiFun AS varchar(2)),2) + '～' + CAST(@intSyuryo AS VARCHAR(2)) + ':' + RIGHT('00'+CAST(@intSyuryoFun AS varchar(2)),2)
					 ,時間帯名前=@varJikanNM
			WHERE    SESSIONID=@varSessionID AND
				     作成日時=@varSysDate AND
				     企業CD=@intKigyoCd AND
				     時間名称>=@varTime AND
				     時間名称<='2400'

			IF @@error <> 0 GOTO Error_RollBack

			/* 時間帯を更新する */
			UPDATE WA_営業報告時間 SET
					  時間帯出力順=@intSyuturyoku
					 ,時間帯名称=CAST(@intKaishi AS VARCHAR(2)) + ':' + RIGHT('00'+CAST(@intKaishiFun AS varchar(2)),2) + '～' + CAST(@intSyuryo AS VARCHAR(2)) + ':' + RIGHT('00'+CAST(@intSyuryoFun AS varchar(2)),2)
					 ,時間帯名前=@varJikanNM
			WHERE    SESSIONID=@varSessionID AND
				     作成日時=@varSysDate AND
				     企業CD=@intKigyoCd AND
				     時間名称>='0000' AND
				     時間名称<@varTimeT

			IF @@error <> 0 GOTO Error_RollBack

		END
	ELSE
		BEGIN


			/* 時間帯を更新する */
			UPDATE WA_営業報告時間 SET
					  時間帯出力順=@intSyuturyoku
					 ,時間帯名称=CAST(@intKaishi AS VARCHAR(2)) + ':' + RIGHT('00'+CAST(@intKaishiFun AS varchar(2)),2) + '～' + CAST(@intSyuryo AS VARCHAR(2)) + ':' + RIGHT('00'+CAST(@intSyuryoFun AS varchar(2)),2)
					 ,時間帯名前=@varJikanNM
			WHERE    SESSIONID=@varSessionID AND
				     作成日時=@varSysDate AND
				     企業CD=@intKigyoCd AND
				     時間名称>=@varTime AND
				     時間名称<@varTimeT

			IF @@error <> 0 GOTO Error_RollBack
		END


	FETCH NEXT FROM main_cursor

	INTO  
	@intSyuturyoku,
	@intKaishi,
	@intSyuryo,
	@intKaishiFun,
	@intSyuryoFun,
	@varJikanNM

END

/*-----------------------*/
/*	カーソルクローズ	   */
/*--------------------- -*/

CLOSE main_cursor

DEALLOCATE main_cursor


/*---------------
      店舗名を更新
---------------*/

	UPDATE WA_営業報告時間 SET
			店舗名称=M_店舗.店舗名称
	FROM WA_営業報告時間 
	LEFT JOIN M_店舗 ON 
		(WA_営業報告時間.企業CD = M_店舗.企業CD) AND
		(WA_営業報告時間.店舗CD = M_店舗.店舗CD)  
	WHERE    SESSIONID=@varSessionID AND
		     作成日時=@varSysDate AND
		     WA_営業報告時間.企業CD=@intKigyoCd

	IF @@error <> 0 GOTO Error_RollBack

/*---------------
      総合計
    合計ﾌﾗｸﾞ=1のとき
---------------*/

IF  @intGoukei=1

	BEGIN

	INSERT INTO WA_営業報告時間
			 (SESSIONID,
			 作成日時,
			 企業CD,
			 店舗CD,
			 店舗名称,
			 時間出力順,
			 時間帯出力順,
			 時間名称,
			 時間帯名称,
			 時間帯名前,
			 組数,
			 組単価,
			 金額客数,
			 金額売上,
			 金額客単価,		
			 累計客数,
			 累計売上,
			 累計客単価,
			 人件費)
			 SELECT
			 @varSessionID,
			 @varSysDate,
			 @intKigyoCd,
			 9999,
			 '総合計',
			 時間出力順,
			 時間帯出力順,
			 時間名称,
			 時間帯名称,
			 時間帯名前,
			 SUM(組数),
			 SUM(組単価),
			 SUM(金額客数),
			 SUM(金額売上),
			 SUM(金額客単価),	
			 SUM(累計客数),
			 SUM(累計売上),
			 SUM(累計客単価),
			 SUM(人件費)
		FROM WA_営業報告時間
		WHERE SESSIONID=@varSessionID AND
			 作成日時=@varSysDate
		GROUP BY 
			企業CD,
			時間出力順,
			時間帯出力順,
			時間名称,
			時間帯名称,
			時間帯名前
	
	IF @@error <> 0 GOTO Error_RollBack

	END

	/* 構成比UPLOAD */ 
	/* 時間ごと */
	UPDATE WA_営業報告時間 SET
			構成比=
			CASE 
			WHEN 金額売上=0 THEN 0
			ELSE CAST((金額売上/WA_WK_営業報告時間.金額売上の合計*100) AS money)
			END
	FROM WA_営業報告時間 LEFT JOIN (
		SELECT 企業CD,
			   店舗CD,
			   SESSIONID,
			   作成日時,
			   SUM(金額売上) AS 金額売上の合計
		FROM WA_営業報告時間
		WHERE    SESSIONID=@varSessionID AND
		    	    作成日時=@varSysDate
		GROUP BY 企業CD, 
			       店舗CD,
			       SESSIONID,
			       作成日時) 
	AS WA_WK_営業報告時間
	ON WA_営業報告時間.企業CD=WA_WK_営業報告時間.企業CD AND
	     WA_営業報告時間.店舗CD=WA_WK_営業報告時間.店舗CD AND
	     WA_営業報告時間.SESSIONID=WA_WK_営業報告時間.SESSIONID AND
	     WA_営業報告時間.作成日時=WA_WK_営業報告時間.作成日時
	WHERE   WA_営業報告時間.SESSIONID=@varSessionID AND
		   WA_営業報告時間.作成日時=@varSysDate

	IF @@error <> 0 GOTO Error_RollBack

	/* 時間帯ごと */
	UPDATE WA_営業報告時間 SET
		時間帯構成比=
		CASE 
		WHEN 時間帯集計.金額売上の合計=0 THEN 0
		ELSE CAST((時間帯集計.金額売上の合計/時間帯合計.金額売上の合計*100) AS money)
		END
	FROM (
	(SELECT 
		SESSIONID, 
		作成日時, 
		企業CD, 
		店舗CD, 
		時間帯出力順, 
		SUM(金額売上) AS 金額売上の合計
	FROM 
		WA_営業報告時間
	WHERE    SESSIONID=@varSessionID AND
		    作成日時=@varSysDate
	GROUP BY 
		SESSIONID, 
		作成日時, 
		企業CD, 
		店舗CD, 
		時間帯出力順
	HAVING 時間帯出力順<>0
	) 
	AS 時間帯集計 
	INNER JOIN 
	(SELECT 
		SESSIONID, 
		作成日時, 
		企業CD, 
		店舗CD, 
		SUM(金額売上) AS 金額売上の合計
	FROM WA_営業報告時間
	WHERE 時間帯出力順<>0 AND
		 SESSIONID=@varSessionID AND
		 作成日時=@varSysDate
	GROUP BY 
		SESSIONID, 
		作成日時, 
		企業CD, 
		店舗CD
	)
	AS 時間帯合計 

	ON (時間帯集計.店舗CD = 時間帯合計.店舗CD) AND
	     (時間帯集計.企業CD = 時間帯合計.企業CD) AND 
	     (時間帯集計.作成日時 = 時間帯合計.作成日時) AND 
	     (時間帯集計.SESSIONID = 時間帯合計.SESSIONID)) 
	INNER JOIN WA_営業報告時間 
	ON (時間帯集計.時間帯出力順 = WA_営業報告時間.時間帯出力順) AND 
	     (時間帯合計.店舗CD = WA_営業報告時間.店舗CD) AND 
	     (時間帯合計.企業CD = WA_営業報告時間.企業CD) AND 
	     (時間帯合計.作成日時 = WA_営業報告時間.作成日時) AND 
	     (時間帯合計.SESSIONID = WA_営業報告時間.SESSIONID)

	IF @@error <> 0 GOTO Error_RollBack



	/* 客数構成比UPLOAD -- 2001/10/12 Otani -- */ 
	/* 時間ごと */
	UPDATE WA_営業報告時間 SET
			客数構成比=
			CASE 
			WHEN 金額客数=0 THEN 0
			ELSE CAST((金額客数/WA_WK_営業報告時間.金額客数の合計*100) AS money)
			END
	FROM WA_営業報告時間 LEFT JOIN (
		SELECT 企業CD,
			   店舗CD,
			   SESSIONID,
			   作成日時,
			   SUM(金額客数) AS 金額客数の合計
		FROM WA_営業報告時間
		WHERE    SESSIONID=@varSessionID AND
		    	    作成日時=@varSysDate
		GROUP BY 企業CD, 
			       店舗CD,
			       SESSIONID,
			       作成日時) 
	AS WA_WK_営業報告時間
	ON WA_営業報告時間.企業CD=WA_WK_営業報告時間.企業CD AND
	     WA_営業報告時間.店舗CD=WA_WK_営業報告時間.店舗CD AND
	     WA_営業報告時間.SESSIONID=WA_WK_営業報告時間.SESSIONID AND
	     WA_営業報告時間.作成日時=WA_WK_営業報告時間.作成日時
	WHERE   WA_営業報告時間.SESSIONID=@varSessionID AND
		   WA_営業報告時間.作成日時=@varSysDate

	IF @@error <> 0 GOTO Error_RollBack

	/* 時間帯ごと */
	UPDATE WA_営業報告時間 SET
		時間帯客数構成比=
		CASE 
		WHEN 時間帯集計.金額客数の合計=0 THEN 0
		ELSE CAST((時間帯集計.金額客数の合計/時間帯合計.金額客数の合計*100) AS money)
		END
	FROM (
	(SELECT 
		SESSIONID, 
		作成日時, 
		企業CD, 
		店舗CD, 
		時間帯出力順, 
		SUM(金額客数) AS 金額客数の合計
	FROM 
		WA_営業報告時間
	WHERE    SESSIONID=@varSessionID AND
		    作成日時=@varSysDate
	GROUP BY 
		SESSIONID, 
		作成日時, 
		企業CD, 
		店舗CD, 
		時間帯出力順
	HAVING 時間帯出力順<>0
	) 
	AS 時間帯集計 
	INNER JOIN 
	(SELECT 
		SESSIONID, 
		作成日時, 
		企業CD, 
		店舗CD, 
		SUM(金額客数) AS 金額客数の合計
	FROM WA_営業報告時間
	WHERE 時間帯出力順<>0 AND
		 SESSIONID=@varSessionID AND
		 作成日時=@varSysDate
	GROUP BY 
		SESSIONID, 
		作成日時, 
		企業CD, 
		店舗CD
	)
	AS 時間帯合計 
	ON (時間帯集計.店舗CD = 時間帯合計.店舗CD) AND
	     (時間帯集計.企業CD = 時間帯合計.企業CD) AND 
	     (時間帯集計.作成日時 = 時間帯合計.作成日時) AND 
	     (時間帯集計.SESSIONID = 時間帯合計.SESSIONID)) 
	INNER JOIN WA_営業報告時間 
	ON (時間帯集計.時間帯出力順 = WA_営業報告時間.時間帯出力順) AND 
	     (時間帯合計.店舗CD = WA_営業報告時間.店舗CD) AND 
	     (時間帯合計.企業CD = WA_営業報告時間.企業CD) AND 
	     (時間帯合計.作成日時 = WA_営業報告時間.作成日時) AND 
	     (時間帯合計.SESSIONID = WA_営業報告時間.SESSIONID)

	IF @@error <> 0 GOTO Error_RollBack



/* コミット */
	COMMIT TRANSACTION		


/* 更新データ件数チェック */
	SET @numKensu=Null

	SELECT @numKensu= COUNT(*)
	FROM  WA_営業報告時間
	WHERE SESSIONID=@varSessionID AND
		 作成日時=@varSysDate

	IF @numKensu=Null or @numKensu=0 RETURN -100


/*正常処理 */
	RETURN 0


/* エラー時処理 */
Error_RollBack:
	ROLLBACK TRANSACTION	/* ロールバック */

	RETURN @@error












GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

