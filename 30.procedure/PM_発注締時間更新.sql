SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  PROCEDURE PM_発注締時間更新
GO

CREATE  PROCEDURE PM_発注締時間更新
	 @intShiiresakiCd 	int				/* 仕入先CD */
	,@intUpdFlg 		int				/* 更新ﾌﾗｸﾞ（1:企業データ 2:営業所データ 3:店舗データ） */
	,@varTodayUpdFlg    varchar(7)		/* 当日納品更新ﾌﾗｸﾞ */
	,@varMeisaiData 	varchar(83)		/* 企業CD（8）・地区または店舗CD(4)・納品日1～7（5×7）・当日納品日1～7（5×7）・削除ﾌﾗｸﾞ(1) */
	,@varShimeTime 		varchar(5)		/* 発注締時間 */
	,@varUserID 		varchar(8)		/* ユーザーＩＤ */
/* add-sta 2005/07/15 by H.Abe */
	,@intHaisoPatternCd	int				/* 配送パターンCD */
/* add-end 2005/07/15 by H.Abe */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PM_発注締時間更新
//  版数		: 002
//  機能概要	: M_発注締時間にデータ更新
//  引数		: @intShiiresakiCd 	仕入先CD
//				  @varMeisaiData 	企業CD（8）・地区または店舗CD(4)・納品日1～7（5×7）・当日納品日1～7（5×7）・削除ﾌﾗｸﾞ(1)
//				  @varUserID 		ユーザーＩＤ
//  戻り値		:
//  備考		:
//  更新履歴　	: 2002/06/10	 Rev 1.0.0 by 中本
//  更新履歴　	: 2002/07/30	 Rev 1.1.0 by 中本 ①企業仕入先マスタにない場合も処理するよう変更②削除機能追加対応
//  更新履歴　	: 2005/07/13     Rev5.7.15 by 安倍 仕入先配送パターン追加対応
//  更新履歴　	: 2013/01/11     Rev13.1.11 by 山村 締時間変更時にカレンダによる締時間登録分が消えるバグ修正
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       */
/*------------------*/

DECLARE @numKigyoCd	 	 	numeric(13,0)	/* 企業CD */
DECLARE @numWKKeyCd	 	 	numeric(4,0)	/* 店舗CDまたは営業所CD */
DECLARE @vcrNohinbi1	 	varchar(5)		/* 納品日1 */
DECLARE @vcrNohinbi2	 	varchar(5)		/* 納品日2 */
DECLARE @vcrNohinbi3	 	varchar(5)		/* 納品日3 */
DECLARE @vcrNohinbi4	 	varchar(5)		/* 納品日4 */
DECLARE @vcrNohinbi5	 	varchar(5)		/* 納品日5 */
DECLARE @vcrNohinbi6	 	varchar(5)		/* 納品日6 */
DECLARE @vcrNohinbi7	 	varchar(5)		/* 納品日7 */
DECLARE @vcrTodayNohinbi1	varchar(5)		/* 当日納品日1 */
DECLARE @vcrTodayNohinbi2	varchar(5)		/* 当日納品日2 */
DECLARE @vcrTodayNohinbi3	varchar(5)		/* 当日納品日3 */
DECLARE @vcrTodayNohinbi4	varchar(5)		/* 当日納品日4 */
DECLARE @vcrTodayNohinbi5	varchar(5)		/* 当日納品日5 */
DECLARE @vcrTodayNohinbi6	varchar(5)		/* 当日納品日6 */
DECLARE @vcrTodayNohinbi7	varchar(5)		/* 当日納品日7 */

DECLARE @vcrNohinbi1_J	 	varchar(5)		/* 納品日1 */
DECLARE @vcrNohinbi2_J	 	varchar(5)		/* 納品日2 */
DECLARE @vcrNohinbi3_J	 	varchar(5)		/* 納品日3 */
DECLARE @vcrNohinbi4_J	 	varchar(5)		/* 納品日4 */
DECLARE @vcrNohinbi5_J	 	varchar(5)		/* 納品日5 */
DECLARE @vcrNohinbi6_J	 	varchar(5)		/* 納品日6 */
DECLARE @vcrNohinbi7_J	 	varchar(5)		/* 納品日7 */
DECLARE @vcrTodayNohinbi1_J	varchar(5)		/* 当日納品日1 */
DECLARE @vcrTodayNohinbi2_J	varchar(5)		/* 当日納品日2 */
DECLARE @vcrTodayNohinbi3_J	varchar(5)		/* 当日納品日3 */
DECLARE @vcrTodayNohinbi4_J	varchar(5)		/* 当日納品日4 */
DECLARE @vcrTodayNohinbi5_J	varchar(5)		/* 当日納品日5 */
DECLARE @vcrTodayNohinbi6_J	varchar(5)		/* 当日納品日6 */
DECLARE @vcrTodayNohinbi7_J	varchar(5)		/* 当日納品日7 */

DECLARE @numChkCd 	 numeric(8,0)			/* 存在チェック用CD */
DECLARE @numIdx int							/* ループカウンタ */
DECLARE @numStart int						/* 開始文字位置 */
DECLARE @varSysDate varchar(19)				/* ｼｽﾃﾑ日付 */

DECLARE @vcrSQL varchar(2000)					/* SQL */
DECLARE @intUpdPhase int 						/* 削除ﾌﾗｸﾞ */

DECLARE @intTikuCd int						/* 地区CD */
DECLARE @intSrchFlg 	 int					/* 上位検索用ﾌﾗｸﾞ */
DECLARE @vcrShimeTime varchar(5)
DECLARE @intTodayUpdCnt  int 				/* 当日発注締時間更新可能件数 */

/*------------------*/
/*       処理      	*/
/*------------------*/
SET @numStart = 1

SET @numKigyoCd	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart,8))				/* 企業CD */
SET @numWKKeyCd	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+8,4))			/* 店舗CDまたは営業所CD */

SET @vcrNohinbi1	=CONVERT(varchar,SUBSTRING(@varMeisaiData,@numStart+12,5))		/* 納品日1 */
SET @vcrNohinbi2	=CONVERT(varchar,SUBSTRING(@varMeisaiData,@numStart+17,5))		/* 納品日2 */
SET @vcrNohinbi3	=CONVERT(varchar,SUBSTRING(@varMeisaiData,@numStart+22,5))		/* 納品日3 */
SET @vcrNohinbi4	=CONVERT(varchar,SUBSTRING(@varMeisaiData,@numStart+27,5))		/* 納品日4 */
SET @vcrNohinbi5	=CONVERT(varchar,SUBSTRING(@varMeisaiData,@numStart+32,5))		/* 納品日5 */
SET @vcrNohinbi6	=CONVERT(varchar,SUBSTRING(@varMeisaiData,@numStart+37,5))		/* 納品日6 */
SET @vcrNohinbi7	=CONVERT(varchar,SUBSTRING(@varMeisaiData,@numStart+42,5))		/* 納品日7 */

SET @vcrTodayNohinbi1	=CONVERT(varchar,SUBSTRING(@varMeisaiData,@numStart+47,5))	/* 当日納品日1 */
SET @vcrTodayNohinbi2	=CONVERT(varchar,SUBSTRING(@varMeisaiData,@numStart+52,5))	/* 当日納品日2 */
SET @vcrTodayNohinbi3	=CONVERT(varchar,SUBSTRING(@varMeisaiData,@numStart+57,5))	/* 当日納品日3 */
SET @vcrTodayNohinbi4	=CONVERT(varchar,SUBSTRING(@varMeisaiData,@numStart+62,5))	/* 当日納品日4 */
SET @vcrTodayNohinbi5	=CONVERT(varchar,SUBSTRING(@varMeisaiData,@numStart+67,5))	/* 当日納品日5 */
SET @vcrTodayNohinbi6	=CONVERT(varchar,SUBSTRING(@varMeisaiData,@numStart+72,5))	/* 当日納品日6 */
SET @vcrTodayNohinbi7	=CONVERT(varchar,SUBSTRING(@varMeisaiData,@numStart+77,5))	/* 当日納品日7 */

SET @intUpdPhase =CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+82,1))				/* 削除ﾌﾗｸﾞ */

SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

BEGIN TRANSACTION	/* トランザクション */

	/* M_企業選択存在ﾁｪｯｸ */
	SET @numChkCd = NULL
	SELECT 
		@numChkCd = 企業CD 
	FROM 
		M_企業選択 
	WHERE
		仕入先CD	= @intShiiresakiCd  
	   AND 企業CD	= @numKigyoCd
	
	IF @numChkCd IS NULL 
	BEGIN
		ROLLBACK TRANSACTION /* ロールバック */
		RETURN 100
	END

	/* 仕入先営業所マスタ存在チェック */
	IF @intUpdFlg = 2
	BEGIN
		SET @numChkCd = NULL
		SELECT 
			@numChkCd = 営業所CD 
		FROM 
			M_仕入先営業所 
		WHERE
			仕入先CD = @intShiiresakiCd  
		   AND 営業所CD = @numWKKeyCd
		
		IF @numChkCd IS NULL 
		BEGIN
			ROLLBACK TRANSACTION	/* ロールバック */
			RETURN 200
		END
	END

	/* 店舗マスタ存在チェック */
	IF @intUpdFlg = 3
	BEGIN
		/* M_店舗存在ﾁｪｯｸ */
		SET @numChkCd = NULL
		SELECT 
			@numChkCd = 店舗CD 
		FROM 
			M_店舗 
		WHERE
			企業CD = @numKigyoCd  
		   AND 店舗CD = @numWKKeyCd
		
		IF @numChkCd IS NULL 
		BEGIN
			ROLLBACK TRANSACTION	/* ロールバック */
			RETURN 200
		END
	END

	/* 削除 */
	IF @intUpdFlg = 1
		DELETE	
		FROM	
			M_発注締時間
		WHERE 
			企業CD			= @numKigyoCd  
		    AND 仕入先CD	= @intShiiresakiCd
		    AND 営業所CD = 0
	        AND 店舗CD = 0
/* add-sta 2005/07/12 by H.Abe */
			AND 配送パターンCD = @intHaisoPatternCd
/* add-end 2005/07/12 by H.Abe */
			AND 発注曜日<>0
	ELSE
		IF @intUpdFlg = 2
			DELETE	
			FROM	
				M_発注締時間
			WHERE 
				企業CD			= @numKigyoCd  
			    AND 仕入先CD	= @intShiiresakiCd
			    AND 営業所CD	= @numWKKeyCd
/* add-sta 2005/07/12 by H.Abe */
				AND 配送パターンCD = @intHaisoPatternCd
/* add-end 2005/07/12 by H.Abe */
				AND 発注曜日<>0
		ELSE
			DELETE	
			FROM	
				M_発注締時間
			WHERE 
				企業CD			= @numKigyoCd  
			    AND 仕入先CD 	= @intShiiresakiCd
			    AND 店舗CD		= @numWKKeyCd
/* add-sta 2005/07/12 by H.Abe */
				AND 配送パターンCD = @intHaisoPatternCd
/* add-end 2005/07/12 by H.Abe */
				AND 発注曜日<>0

	IF @@error <> 0 GOTO Error_RollBack

	IF @intUpdPhase = 1 /* 削除時はここで終わり */
	BEGIN
		COMMIT TRANSACTION		/* コミット */
		RETURN 0
	END

	/*----- 追加（通常納品）---------------------------------------------------------------------------------------------- */
	/* 上位の発注情報取得 */
	IF @intUpdFlg = 3	
	BEGIN
		/* 営業所CD取得 */
		SET @intTikuCd = NULL
		SELECT
			@intTikuCd = 営業所CD
		FROM
			M_仕入先営業所設定
		WHERE
			企業CD=@numKigyoCd
			AND 仕入先CD=@intShiiresakiCd
			AND 店舗CD=@numWKKeyCd

		/* 営業所が設定されている場合は営業所の発注締時間情報を検索 */
		IF @intTikuCd IS NOT NULL
		BEGIN
			SET @vcrNohinbi1_J = NULL		/* 発注締時間1 */
			SET @vcrNohinbi2_J = NULL		/* 発注締時間2 */
			SET @vcrNohinbi3_J = NULL		/* 発注締時間3 */
			SET @vcrNohinbi4_J = NULL		/* 発注締時間4 */
			SET @vcrNohinbi5_J = NULL		/* 発注締時間5 */
			SET @vcrNohinbi6_J = NULL		/* 発注締時間6 */
			SET @vcrNohinbi7_J = NULL		/* 発注締時間7 */
			SET @vcrTodayNohinbi1_J = NULL		/* 当日発注締時間1 */
			SET @vcrTodayNohinbi2_J = NULL		/* 当日発注締時間2 */
			SET @vcrTodayNohinbi3_J = NULL		/* 当日発注締時間3 */
			SET @vcrTodayNohinbi4_J = NULL		/* 当日発注締時間4 */
			SET @vcrTodayNohinbi5_J = NULL		/* 当日発注締時間5 */
			SET @vcrTodayNohinbi6_J = NULL		/* 当日発注締時間6 */
			SET @vcrTodayNohinbi7_J = NULL		/* 当日発注締時間7 */

			SELECT 
				@vcrNohinbi1_J =MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=1 THEN M_発注締時間.発注締時間 END)
				,@vcrNohinbi2_J = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=2 THEN M_発注締時間.発注締時間 END)
				,@vcrNohinbi3_J = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=3 THEN M_発注締時間.発注締時間 END)
				,@vcrNohinbi4_J = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=4 THEN M_発注締時間.発注締時間 END)
				,@vcrNohinbi5_J = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=5 THEN M_発注締時間.発注締時間 END)
				,@vcrNohinbi6_J = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=6 THEN M_発注締時間.発注締時間 END)
				,@vcrNohinbi7_J = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=7 THEN M_発注締時間.発注締時間 END)
				,@vcrTodayNohinbi1_J =MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=1 THEN M_発注締時間.発注締時間 END)
				,@vcrTodayNohinbi2_J = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=2 THEN M_発注締時間.発注締時間 END)
				,@vcrTodayNohinbi3_J = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=3 THEN M_発注締時間.発注締時間 END)
				,@vcrTodayNohinbi4_J = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=4 THEN M_発注締時間.発注締時間 END)
				,@vcrTodayNohinbi5_J = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=5 THEN M_発注締時間.発注締時間 END)
				,@vcrTodayNohinbi6_J = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=6 THEN M_発注締時間.発注締時間 END)
				,@vcrTodayNohinbi7_J = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=7 THEN M_発注締時間.発注締時間 END)
			FROM 
				M_発注締時間 
			WHERE 
				M_発注締時間.仕入先CD = @intShiiresakiCd  
				AND M_発注締時間.店舗CD=0
				AND M_発注締時間.企業CD=@numKigyoCd
				AND M_発注締時間.発注日='9999/99/99' 
				AND M_発注締時間.営業所CD=@intTikuCd
/* add-sta 2005/07/12 by H.Abe */
				AND M_発注締時間.配送パターンCD = @intHaisoPatternCd
/* add-end 2005/07/12 by H.Abe */
			GROUP BY 
				M_発注締時間.企業CD,M_発注締時間.店舗CD,M_発注締時間.仕入先CD	

			SET @numIdx = 1
			WHILE @numIdx<=7	
			BEGIN	
				IF (SUBSTRING(@varTodayUpdFlg,@numIdx,1)=0)
				BEGIN
					IF @numIdx = 1 
					BEGIN 
						SET @vcrTodayNohinbi1 = '00:00' 
						SET @vcrTodayNohinbi1_J = '00:00' 
					END
					ELSE 
						IF @numIdx = 2 
						BEGIN 
							SET @vcrTodayNohinbi2 = '00:00' 
							SET @vcrTodayNohinbi2_J = '00:00' 
						END
						ELSE
							IF @numIdx = 3 
							BEGIN 
								SET @vcrTodayNohinbi3 = '00:00' 
								SET @vcrTodayNohinbi3_J = '00:00'
							END 
							ELSE  
								IF @numIdx = 4 
								BEGIN 
									SET @vcrTodayNohinbi4 = '00:00' 
									SET @vcrTodayNohinbi4_J = '00:00' 
								END
								ELSE 
									IF @numIdx = 5 
									BEGIN 
										SET @vcrTodayNohinbi5 = '00:00' 
										SET @vcrTodayNohinbi5_J = '00:00' 
									END
									ELSE  
										IF @numIdx = 6 
										BEGIN 
											SET @vcrTodayNohinbi6 = '00:00' 
											SET @vcrTodayNohinbi6_J = '00:00' 
										END
										ELSE
										BEGIN 
											SET @vcrTodayNohinbi7 = '00:00' 
											SET @vcrTodayNohinbi7_J = '00:00' 
										END
				END
				SET @numIdx = @numIdx + 1
			END

			/* 地区の発注情報と等しい場合、登録不要 */
			IF @vcrNohinbi1_J IS NOT NULL
			BEGIN
				IF ((@vcrNohinbi1 = @vcrNohinbi1_J) AND (@vcrNohinbi2 = @vcrNohinbi2_J) AND (@vcrNohinbi3 = @vcrNohinbi3_J)
				AND (@vcrNohinbi4 = @vcrNohinbi4_J) AND (@vcrNohinbi5 = @vcrNohinbi5_J) AND (@vcrNohinbi6 = @vcrNohinbi6_J)
				AND (@vcrNohinbi7 = @vcrNohinbi7_J) AND (@vcrTodayNohinbi1 = @vcrTodayNohinbi1_J) AND (@vcrTodayNohinbi2 = @vcrTodayNohinbi2_J)
				AND (@vcrTodayNohinbi3 = @vcrTodayNohinbi3_J) AND (@vcrTodayNohinbi4 = @vcrTodayNohinbi4_J)
				AND (@vcrTodayNohinbi5 = @vcrTodayNohinbi5_J) AND (@vcrTodayNohinbi6 = @vcrTodayNohinbi6_J) AND (@vcrTodayNohinbi7 = @vcrTodayNohinbi7_J))
				BEGIN
					COMMIT TRANSACTION		/* コミット */
					RETURN 0
				END	
				ELSE /* 地区の発注情報が存在し、店舗の情報と異なったので更新可能 */
					SET @intSrchFlg = 0
			END				
			ELSE /* 地区の発注情報が未存在のため企業の発注情報を検索する */
				SET @intSrchFlg = 1
		END	
		ELSE /* 地区が未設定のため企業の発注情報を検索する */
			SET @intSrchFlg = 1
	END

	/* M_配送基本を検索 */
	IF @intUpdFlg = 2 OR (@intUpdFlg = 3 AND @intSrchFlg = 1)
	BEGIN
		SET @vcrNohinbi1_J = NULL		/* 発注締時間1 */
		SET @vcrNohinbi2_J = NULL		/* 発注締時間2 */
		SET @vcrNohinbi3_J = NULL		/* 発注締時間3 */
		SET @vcrNohinbi4_J = NULL		/* 発注締時間4 */
		SET @vcrNohinbi5_J = NULL		/* 発注締時間5 */
		SET @vcrNohinbi6_J = NULL		/* 発注締時間6 */
		SET @vcrNohinbi7_J = NULL		/* 発注締時間7 */
		SET @vcrTodayNohinbi1_J = NULL		/* 当日発注締時間1 */
		SET @vcrTodayNohinbi2_J = NULL		/* 当日発注締時間2 */
		SET @vcrTodayNohinbi3_J = NULL		/* 当日発注締時間3 */
		SET @vcrTodayNohinbi4_J = NULL		/* 当日発注締時間4 */
		SET @vcrTodayNohinbi5_J = NULL		/* 当日発注締時間5 */
		SET @vcrTodayNohinbi6_J = NULL		/* 当日発注締時間6 */
		SET @vcrTodayNohinbi7_J = NULL		/* 当日発注締時間7 */

		SELECT 
			@vcrNohinbi1_J =MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=1 THEN M_発注締時間.発注締時間 END)
			,@vcrNohinbi2_J = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=2 THEN M_発注締時間.発注締時間 END)
			,@vcrNohinbi3_J = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=3 THEN M_発注締時間.発注締時間 END)
			,@vcrNohinbi4_J = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=4 THEN M_発注締時間.発注締時間 END)
			,@vcrNohinbi5_J = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=5 THEN M_発注締時間.発注締時間 END)
			,@vcrNohinbi6_J = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=6 THEN M_発注締時間.発注締時間 END)
			,@vcrNohinbi7_J = MAX(CASE WHEN M_発注締時間.当日納品区分=0 AND 発注曜日=7 THEN M_発注締時間.発注締時間 END)
			,@vcrTodayNohinbi1_J =MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=1 THEN M_発注締時間.発注締時間 END)
			,@vcrTodayNohinbi2_J = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=2 THEN M_発注締時間.発注締時間 END)
			,@vcrTodayNohinbi3_J = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=3 THEN M_発注締時間.発注締時間 END)
			,@vcrTodayNohinbi4_J = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=4 THEN M_発注締時間.発注締時間 END)
			,@vcrTodayNohinbi5_J = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=5 THEN M_発注締時間.発注締時間 END)
			,@vcrTodayNohinbi6_J = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=6 THEN M_発注締時間.発注締時間 END)
			,@vcrTodayNohinbi7_J = MAX(CASE WHEN M_発注締時間.当日納品区分=1 AND 発注曜日=7 THEN M_発注締時間.発注締時間 END)
		FROM 
			M_発注締時間 
		WHERE 
			M_発注締時間.仕入先CD = @intShiiresakiCd  
			AND M_発注締時間.店舗CD=0
			AND M_発注締時間.企業CD=@numKigyoCd
			AND M_発注締時間.発注日='9999/99/99' 
			AND M_発注締時間.営業所CD=0
/* add-sta 2005/07/12 by H.Abe */
			AND M_発注締時間.配送パターンCD = @intHaisoPatternCd
/* add-end 2005/07/12 by H.Abe */
		GROUP BY 
			M_発注締時間.企業CD,M_発注締時間.仕入先CD	

		SET @intTodayUpdCnt = 0
		SET @numIdx = 1
		WHILE @numIdx<=7	
		BEGIN	
			IF (SUBSTRING(@varTodayUpdFlg,@numIdx,1)=0)
			BEGIN
				IF @numIdx = 1 
				BEGIN 
					SET @vcrTodayNohinbi1 = '00:00' 
					SET @vcrTodayNohinbi1_J = '00:00'
				END 
				ELSE 
					IF @numIdx = 2 
					BEGIN 
						SET @vcrTodayNohinbi2 = '00:00' 
						SET @vcrTodayNohinbi2_J = '00:00' 
					END
					ELSE  
						IF @numIdx = 3 
						BEGIN 
							SET @vcrTodayNohinbi3 = '00:00' 
							SET @vcrTodayNohinbi3_J = '00:00' 
						END
						ELSE  
							IF @numIdx = 4 
							BEGIN 
								SET @vcrTodayNohinbi4 = '00:00' 
								SET @vcrTodayNohinbi4_J = '00:00' 
							END
							ELSE 
								IF @numIdx = 5
								BEGIN 
									SET @vcrTodayNohinbi5 = '00:00' 
									SET @vcrTodayNohinbi5_J = '00:00'
								END 
								ELSE  
									IF @numIdx = 6 
									BEGIN 
										SET @vcrTodayNohinbi6 = '00:00' 
										SET @vcrTodayNohinbi6_J = '00:00'
									END 
									ELSE
									BEGIN 
										SET @vcrTodayNohinbi7 = '00:00' 
										SET @vcrTodayNohinbi7_J = '00:00' 
									END
			END
			ELSE
			BEGIN
				SET @intTodayUpdCnt = @intTodayUpdCnt + 1
			END
			SET @numIdx = @numIdx + 1
		END

		IF @vcrNohinbi1_J IS NOT NULL
		BEGIN	/* 企業の発注情報と等しい場合、登録不要 */
			IF ((@vcrNohinbi1 = @vcrNohinbi1_J) AND (@vcrNohinbi2 = @vcrNohinbi2_J) AND (@vcrNohinbi3 = @vcrNohinbi3_J)
			AND (@vcrNohinbi4 = @vcrNohinbi4_J) AND (@vcrNohinbi5 = @vcrNohinbi5_J) AND (@vcrNohinbi6 = @vcrNohinbi6_J)
			AND (@vcrNohinbi7 = @vcrNohinbi7_J) AND (@vcrTodayNohinbi1 = @vcrTodayNohinbi1_J) AND (@vcrTodayNohinbi2 = @vcrTodayNohinbi2_J)
			AND (@vcrTodayNohinbi3 = @vcrTodayNohinbi3_J) AND (@vcrTodayNohinbi4 = @vcrTodayNohinbi4_J)
			AND (@vcrTodayNohinbi5 = @vcrTodayNohinbi5_J) AND (@vcrTodayNohinbi6 = @vcrTodayNohinbi6_J) AND (@vcrTodayNohinbi7 = @vcrTodayNohinbi7_J))
			BEGIN
				COMMIT TRANSACTION		/* コミット */
				RETURN 0	
			END
		END
		ELSE				
		BEGIN	/* 企業の発注情報が登録されていない場合、M_企業仕入先の発注締時間の登録不要 */
			/*発注締時間取得*/
			SET @vcrShimeTime = NULL
			SELECT 
				@vcrShimeTime = 発注締時間 
			FROM 
				M_企業仕入先 
			WHERE
				企業CD = @numKigyoCd 
				AND 仕入先CD = @intShiiresakiCd

			IF @vcrShimeTime IS NOT NULL AND 
			   (@intTodayUpdCnt = 0) AND
			   ((@vcrNohinbi1=@vcrShimeTime) AND (@vcrNohinbi2=@vcrShimeTime) AND (@vcrNohinbi3=@vcrShimeTime)
			   AND (@vcrNohinbi4=@vcrShimeTime) AND (@vcrNohinbi5=@vcrShimeTime) AND (@vcrNohinbi6=@vcrShimeTime) AND (@vcrNohinbi7=@vcrShimeTime))			
			BEGIN
				COMMIT TRANSACTION		/* コミット */
				RETURN 0	
			END
		END	
	END				

	SET @numIdx = 1
	WHILE @numIdx<=7	
	BEGIN	
/* upd-sta 2005/07/13 by H.Abe */
		SET @vcrSQL = 'INSERT INTO M_発注締時間(' +  
					  '企業CD,配送パターンCD,店舗CD,仕入先CD,営業所CD,発注曜日,発注日,当日納品区分,発注締時間' + 
					  ',ﾕｰｻﾞID,更新日付' + 
					  ')VALUES(' + 
					  CONVERT(varchar,@numKigyoCd) + ',' + CONVERT(varchar,@intHaisoPatternCd)
/*		SET @vcrSQL = 'INSERT INTO M_発注締時間(' +  
					  '企業CD,店舗CD,仕入先CD,営業所CD,発注曜日,発注日,当日納品区分,発注締時間' + 
					  ',ﾕｰｻﾞID,更新日付' + 
					  ')VALUES(' + 
					  CONVERT(varchar,@numKigyoCd)	*/
/* upd-end 2005/07/13 by H.Abe */
		/*　店舗データ時 */
		IF @intUpdFlg = 3
			SET @vcrSQL = @vcrSQL + ',' + CONVERT(varchar,@numWKKeyCd)
		ELSE
			SET @vcrSQL = @vcrSQL + ',0'

		SET @vcrSQL = @vcrSQL + ',' + CONVERT(varchar,@intShiiresakiCd)
		
		/*　営業所データ時 */
		IF @intUpdFlg = 2
			SET @vcrSQL = @vcrSQL + ',' + CONVERT(varchar,@numWKKeyCd)
		ELSE
			SET @vcrSQL = @vcrSQL + ',0'

		SET @vcrSQL = @vcrSQL + ',' + CONVERT(varchar,@numIdx) + ',' + '''' + '9999/99/99' + ''''  
		
		SET @vcrSQL = @vcrSQL + ',0' 
		
		SET @vcrSQL = @vcrSQL + ',' + '''' + 
		CASE WHEN @numIdx = 1 THEN 
			CONVERT(varchar,@vcrNohinbi1) 
		ELSE 
			CASE WHEN @numIdx = 2 THEN 
				CONVERT(varchar,@vcrNohinbi2)
			ELSE  
				CASE WHEN @numIdx = 3 THEN 
					CONVERT(varchar,@vcrNohinbi3)
				ELSE  
					CASE WHEN @numIdx = 4 THEN 
						CONVERT(varchar,@vcrNohinbi4)
					ELSE 
						CASE WHEN @numIdx = 5 THEN 
							CONVERT(varchar,@vcrNohinbi5)
						ELSE  
							CASE WHEN @numIdx = 6 THEN 
								CONVERT(varchar,@vcrNohinbi6)
							ELSE 
								CONVERT(varchar,@vcrNohinbi7)
							END
						END
					END
				END
			END
		END	 
		
		SET @vcrSQL = @vcrSQL + '''' + 
					  ',' + '''' + @varUserID + '''' + 	
					  ',' + '''' + @varSysDate + '''' + ')'	
 
		/* 更新実行 */
		EXECUTE(@vcrSQL) 

		IF @@error <> 0 GOTO Error_RollBack

		SET @numIdx = @numIdx + 1

	END


	/*----- 追加（当日納品）---------------------------------------------------------------------------------------------- */
	SET @numIdx = 1
	WHILE @numIdx<=7	
	BEGIN	
		IF (SUBSTRING(@varTodayUpdFlg,@numIdx,1)<>0)
		BEGIN
/* upd-sta 2005/07/13 by H.Abe */
			SET @vcrSQL = 'INSERT INTO M_発注締時間(' +  
						  '企業CD,配送パターンCD,店舗CD,仕入先CD,営業所CD,発注曜日,発注日,当日納品区分,発注締時間' + 
						  ',ﾕｰｻﾞID,更新日付' + 
						  ')VALUES(' + 
						  CONVERT(varchar,@numKigyoCd) + ',' + CONVERT(varchar,@intHaisoPatternCd)
/*			SET @vcrSQL = 'INSERT INTO M_発注締時間(' +  
						  '企業CD,店舗CD,仕入先CD,営業所CD,発注曜日,発注日,当日納品区分,発注締時間' + 
						  ',ﾕｰｻﾞID,更新日付' + 
						  ')VALUES(' + 
						  CONVERT(varchar,@numKigyoCd)	*/
/* upd-end 2005/07/13 by H.Abe */
			/*　店舗データ時 */
			IF @intUpdFlg = 3
				SET @vcrSQL = @vcrSQL + ',' + CONVERT(varchar,@numWKKeyCd)
			ELSE
				SET @vcrSQL = @vcrSQL + ',0'
	
			SET @vcrSQL = @vcrSQL + ',' + CONVERT(varchar,@intShiiresakiCd)
			
			/*　営業所データ時 */
			IF @intUpdFlg = 2
				SET @vcrSQL = @vcrSQL + ',' + CONVERT(varchar,@numWKKeyCd)
			ELSE
				SET @vcrSQL = @vcrSQL + ',0'

			SET @vcrSQL = @vcrSQL + ',' + CONVERT(varchar,@numIdx) + ',' + '''' + '9999/99/99' + '''' + 
						  ',1,' + '''' + CONVERT(varchar,SUBSTRING(@varMeisaiData,43+(5*@numIdx),5)) + '''' + 
						  ',' + '''' + @varUserID + '''' + 	
						  ',' + '''' + @varSysDate + '''' + ')'	
 
			/* 更新実行 */
			EXECUTE(@vcrSQL) 

			IF @@error <> 0 GOTO Error_RollBack
		END

		SET @numIdx = @numIdx + 1

	END

	/*----- 発注締時間更新---------------------------------------------------------------------------------------------- */
	/*存在ﾁｪｯｸ*/
	SET @numChkCd = NULL
	SELECT 
		@numChkCd = 企業CD 
	FROM 
		M_企業仕入先 
	WHERE
		企業CD = @numKigyoCd 
		AND 仕入先CD = @intShiiresakiCd
	
	IF @numChkCd IS NOT NULL 	/* 存在する場合のみ */
	BEGIN
		UPDATE 
			M_企業仕入先
		SET 
			発注締時間 = @varShimeTime
	        ,ﾕｰｻﾞID = @varUserID
	        ,更新日付 = @varSysDate
		WHERE
			企業CD = @numKigyoCd 
			AND 仕入先CD = @intShiiresakiCd
			
		IF @@error <> 0 GOTO Error_RollBack
	END

COMMIT TRANSACTION		/* コミット */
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
