if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_配送マスタ更新]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_配送マスタ更新]
GO


SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE   PROCEDURE PM_配送マスタ更新
	 @intShiiresakiCd 	int				/* 仕入先CD */
	,@intUpdFlg 		int				/* 更新ﾌﾗｸﾞ（1:M_配送基本 2:M_配送基本地区 3:M_配送基本店舗） */
	,@varMeisaiData 	varchar(31)		/* 企業CD（8）・地区または店舗CD(4)・納品日1～7（1）・当日納品日1～7（1）・削除ﾌﾗｸﾞ（1）*/
	,@varUserID 		varchar(8)		/* ユーザーＩＤ */
	,@intHaisoPatternCd	int				/* 配送パターンコード */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PM_配送マスタ更新
//  版数		: 001
//  機能概要	: M_配送基本、M_配送基本地区、M_配送基本店舗にデータ更新
//  引数		: @intShiiresakiCd 	仕入先CD
//              : @intHaisoPatternCd 配送パターンコード
//				  @varMeisaiData 	企業CD（8）・地区または店舗CD(4)・納品日1～7（1）・当日納品日1～7（1）・削除ﾌﾗｸﾞ（1）
//				  @varUserID 		ユーザーＩＤ
//  戻り値		:
//  備考		:
//  更新履歴　	: 2002/06/10 Rev 1.0.0 by 中本
//  　　　　	: 2002/07/30 Rev 1.1.0 by 中本 削除機能追加対応
//  　　　　	: 2002/10/11 Rev 1.1.1 by 宮城 更新判断修正
//              : 2005/07/12 Rev5.7.15 by 安倍 仕入先配送パターン追加対応
//              : 2007/06/12 Rev7.6.12 by 安倍 通常配送に全て配送設定無しの設定を可能とする
//              : 2007/07/10 Rev7.7.10 by 安倍 基本配送以外の場合に上位設定なしでも下位の登録ができるように対応
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       */
/*------------------*/

DECLARE @numKigyoCd	 	 	numeric(13,0)		/* 企業CD */
DECLARE @numWKKeyCd	 	 	numeric(4,0)		/* 店舗CDまたは営業所CD */

DECLARE @numNohinbi1	 	numeric(1,0)		/* 納品日1 */
DECLARE @numNohinbi2	 	numeric(1,0)		/* 納品日2 */
DECLARE @numNohinbi3	 	numeric(1,0)		/* 納品日3 */
DECLARE @numNohinbi4	 	numeric(1,0)		/* 納品日4 */
DECLARE @numNohinbi5	 	numeric(1,0)		/* 納品日5 */
DECLARE @numNohinbi6	 	numeric(1,0)		/* 納品日6 */
DECLARE @numNohinbi7	 	numeric(1,0)		/* 納品日7 */
DECLARE @numTodayNohinbi1	numeric(1,0)		/* 当日納品日1 */
DECLARE @numTodayNohinbi2	numeric(1,0)		/* 当日納品日2 */
DECLARE @numTodayNohinbi3	numeric(1,0)		/* 当日納品日3 */
DECLARE @numTodayNohinbi4	numeric(1,0)		/* 当日納品日4 */
DECLARE @numTodayNohinbi5	numeric(1,0)		/* 当日納品日5 */
DECLARE @numTodayNohinbi6	numeric(1,0)		/* 当日納品日6 */
DECLARE @numTodayNohinbi7	numeric(1,0)		/* 当日納品日7 */

DECLARE @numNohinbi1_J	 	numeric(1,0)		/* 納品日1 */
DECLARE @numNohinbi2_J	 	numeric(1,0)		/* 納品日2 */
DECLARE @numNohinbi3_J	 	numeric(1,0)		/* 納品日3 */
DECLARE @numNohinbi4_J	 	numeric(1,0)		/* 納品日4 */
DECLARE @numNohinbi5_J	 	numeric(1,0)		/* 納品日5 */
DECLARE @numNohinbi6_J	 	numeric(1,0)		/* 納品日6 */
DECLARE @numNohinbi7_J	 	numeric(1,0)		/* 納品日7 */
DECLARE @numTodayNohinbi1_J	numeric(1,0)		/* 当日納品日1 */
DECLARE @numTodayNohinbi2_J	numeric(1,0)		/* 当日納品日2 */
DECLARE @numTodayNohinbi3_J	numeric(1,0)		/* 当日納品日3 */
DECLARE @numTodayNohinbi4_J	numeric(1,0)		/* 当日納品日4 */
DECLARE @numTodayNohinbi5_J	numeric(1,0)		/* 当日納品日5 */
DECLARE @numTodayNohinbi6_J	numeric(1,0)		/* 当日納品日6 */
DECLARE @numTodayNohinbi7_J	numeric(1,0)		/* 当日納品日7 */

DECLARE @numChkCd 	 numeric(8,0)			/* 存在チェック用CD */
DECLARE @numIdx int							/* ループカウンタ */
DECLARE @numStart int						/* 開始文字位置 */
DECLARE @varSysDate varchar(19)				/* ｼｽﾃﾑ日付 */
DECLARE @intUpdPhase int 						/* 削除ﾌﾗｸﾞ */

DECLARE @numChikuCd 	 numeric(4,0)			/* 地区CD */
DECLARE @intSrchFlg 	 int					/*  */

/*------------------*/
/*       処理      	*/
/*------------------*/
SET @numStart = 1

SET @numKigyoCd	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart,8))				/* 企業CD */
SET @numWKKeyCd	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+8,4))			/* 店舗CDまたは営業所CD */

SET @numNohinbi1	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+12,1))		/* 納品日1 */
SET @numNohinbi2	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+13,1))		/* 納品日2 */
SET @numNohinbi3	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+14,1))		/* 納品日3 */
SET @numNohinbi4	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+15,1))		/* 納品日4 */
SET @numNohinbi5	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+16,1))		/* 納品日5 */
SET @numNohinbi6	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+17,1))		/* 納品日6 */
SET @numNohinbi7	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+18,1))		/* 納品日7 */

SET @numTodayNohinbi1	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+19,1))	/* 当日納品日1 */
SET @numTodayNohinbi2	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+20,1))	/* 当日納品日2 */
SET @numTodayNohinbi3	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+21,1))	/* 当日納品日3 */
SET @numTodayNohinbi4	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+22,1))	/* 当日納品日4 */
SET @numTodayNohinbi5	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+23,1))	/* 当日納品日5 */
SET @numTodayNohinbi6	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+24,1))	/* 当日納品日6 */
SET @numTodayNohinbi7	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+25,1))	/* 当日納品日7 */

SET @intUpdPhase = CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+26,1))		/* 削除ﾌﾗｸﾞ */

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
			M_配送基本
		WHERE 
			企業CD			= @numKigyoCd  
		    AND 仕入先CD	= @intShiiresakiCd
			AND 配送パターンCD = @intHaisoPatternCd
	ELSE
		IF @intUpdFlg = 2
			DELETE	
			FROM	
				M_配送基本地区
			WHERE 
				企業CD			= @numKigyoCd  
			    AND 仕入先CD	= @intShiiresakiCd
			    AND 地区CD		= @numWKKeyCd
				AND 配送パターンCD = @intHaisoPatternCd
		ELSE
			DELETE	
			FROM	
				M_配送基本店舗
			WHERE 
				企業CD			= @numKigyoCd  
			    AND 仕入先CD 	= @intShiiresakiCd
			    AND 店舗CD		= @numWKKeyCd
				AND 配送パターンCD = @intHaisoPatternCd

	IF @@error <> 0 GOTO Error_RollBack

	IF @intUpdPhase = 1 /* 削除時はここで終わり */
	BEGIN
		COMMIT TRANSACTION		/* コミット */
		RETURN 0
	END

	/*---M_配送基本----------------------------------------------------------------------------------------------------------  */
	IF @intUpdFlg = 1
	BEGIN
/* del-sta 2007/06/12 by Abe */
		/* 追加（通常納品） */
/*		IF ((@numNohinbi1<>0) OR (@numNohinbi2<>0) OR (@numNohinbi3<>0) OR (@numNohinbi4<>0)
		OR (@numNohinbi5<>0) OR (@numNohinbi6<>0) OR (@numNohinbi7<>0))
		BEGIN
*/
/* del-end 2007/06/12 by Abe */
			INSERT INTO M_配送基本( 
				企業CD,仕入先CD,当日納品区分
				,配送パターンCD
				,納品日1,納品日2,納品日3,納品日4,納品日5,納品日6,納品日7 
				,ﾕｰｻﾞID,更新日付
			)VALUES(
				@numKigyoCd,@intShiiresakiCd,0 
				,@intHaisoPatternCd
				,@numNohinbi1,@numNohinbi2,@numNohinbi3,@numNohinbi4,@numNohinbi5,@numNohinbi6,@numNohinbi7
				,@varUserID,@varSysDate
			)
		
			IF @@error <> 0 GOTO Error_RollBack
/* del-sta 2007/06/12 by Abe */
/*		END
*/
/* del-end 2007/06/12 by Abe */

		/* 追加（当日納品） */
		IF ((@numTodayNohinbi1<>0) OR (@numTodayNohinbi2<>0) OR (@numTodayNohinbi3<>0)
		OR (@numTodayNohinbi4<>0) OR (@numTodayNohinbi5<>0) OR (@numTodayNohinbi6<>0) OR (@numTodayNohinbi7<>0))
		BEGIN
			INSERT INTO M_配送基本( 
				企業CD,仕入先CD,当日納品区分
				,配送パターンCD
				,納品日1,納品日2,納品日3,納品日4,納品日5,納品日6,納品日7 
				,ﾕｰｻﾞID,更新日付
			)VALUES(
				@numKigyoCd,@intShiiresakiCd,1 
				,@intHaisoPatternCd
				,@numTodayNohinbi1,@numTodayNohinbi2,@numTodayNohinbi3,@numTodayNohinbi4,@numTodayNohinbi5,@numTodayNohinbi6,@numTodayNohinbi7
				,@varUserID,@varSysDate
			)
			IF @@error <> 0 GOTO Error_RollBack

/* del-sta 2007/06/12 by Abe */
			/* 通常納品が登録されていない場合は、前日発注日を設定して更新 */
/*			IF ((@numNohinbi1=0) AND (@numNohinbi2=0) AND (@numNohinbi3=0) AND (@numNohinbi4=0)
			AND (@numNohinbi5=0) AND (@numNohinbi6=0) AND (@numNohinbi7=0))
			BEGIN
				INSERT INTO M_配送基本( 
					企業CD,仕入先CD,当日納品区分
					,配送パターンCD
					,納品日1,納品日2,納品日3,納品日4,納品日5,納品日6,納品日7 
					,ﾕｰｻﾞID,更新日付
				)VALUES(
					@numKigyoCd,@intShiiresakiCd,0 
					,@intHaisoPatternCd
					,7,1,2,3,4,5,6
					,@varUserID,@varSysDate
				)
				IF @@error <> 0 GOTO Error_RollBack
			END
*/
/* del-end 2007/06/12 by Abe */
		END
	END
	/*---M_配送基本地区----------------------------------------------------------------------------------------------------------  */
	ELSE IF @intUpdFlg = 2
	BEGIN
		/* 企業の発注情報取得*/
		IF ((@numNohinbi1<>0) OR (@numNohinbi2<>0) OR (@numNohinbi3<>0) OR (@numNohinbi4<>0)
		OR (@numNohinbi5<>0) OR (@numNohinbi6<>0) OR (@numNohinbi7<>0) OR (@numTodayNohinbi1<>0)
		OR (@numTodayNohinbi2<>0) OR (@numTodayNohinbi3<>0) OR (@numTodayNohinbi4<>0)
		OR (@numTodayNohinbi5<>0) OR (@numTodayNohinbi6<>0) OR (@numTodayNohinbi7<>0))
		BEGIN	
			SET @numNohinbi1_J	 	= NULL		/* 納品日1 */
			SET @numNohinbi2_J	 	= NULL		/* 納品日2 */
			SET @numNohinbi3_J	 	= NULL		/* 納品日3 */
			SET @numNohinbi4_J	 	= NULL		/* 納品日4 */
			SET @numNohinbi5_J	 	= NULL		/* 納品日5 */
			SET @numNohinbi6_J	 	= NULL		/* 納品日6 */
			SET @numNohinbi7_J	 	= NULL		/* 納品日7 */
			SET @numTodayNohinbi1_J	= NULL		/* 当日納品日1 */
			SET @numTodayNohinbi2_J	= NULL		/* 当日納品日2 */
			SET @numTodayNohinbi3_J	= NULL		/* 当日納品日3 */
			SET @numTodayNohinbi4_J	= NULL		/* 当日納品日4 */
			SET @numTodayNohinbi5_J	= NULL		/* 当日納品日5 */
			SET @numTodayNohinbi6_J	= NULL		/* 当日納品日6 */
			SET @numTodayNohinbi7_J	= NULL		/* 当日納品日7 */

			SELECT 
				@numNohinbi1_J = SUM(CASE WHEN 当日納品区分=0 then 納品日1 ELSE 0 END)
				,@numNohinbi2_J = SUM(CASE WHEN 当日納品区分=0 then 納品日2 ELSE 0 END)
				,@numNohinbi3_J = SUM(CASE WHEN 当日納品区分=0 then 納品日3 ELSE 0 END)
				,@numNohinbi4_J = SUM(CASE WHEN 当日納品区分=0 then 納品日4 ELSE 0 END)
				,@numNohinbi5_J = SUM(CASE WHEN 当日納品区分=0 then 納品日5 ELSE 0 END)
				,@numNohinbi6_J = SUM(CASE WHEN 当日納品区分=0 then 納品日6 ELSE 0 END)
				,@numNohinbi7_J = SUM(CASE WHEN 当日納品区分=0 then 納品日7 ELSE 0 END)
				,@numTodayNohinbi1_J	= SUM(CASE WHEN 当日納品区分=1 then 納品日1 ELSE 0 END)
				,@numTodayNohinbi2_J	= SUM(CASE WHEN 当日納品区分=1 then 納品日2 ELSE 0 END)
				,@numTodayNohinbi3_J	= SUM(CASE WHEN 当日納品区分=1 then 納品日3 ELSE 0 END)
				,@numTodayNohinbi4_J	= SUM(CASE WHEN 当日納品区分=1 then 納品日4 ELSE 0 END)
				,@numTodayNohinbi5_J	= SUM(CASE WHEN 当日納品区分=1 then 納品日5 ELSE 0 END)
				,@numTodayNohinbi6_J	= SUM(CASE WHEN 当日納品区分=1 then 納品日6 ELSE 0 END)
				,@numTodayNohinbi7_J	= SUM(CASE WHEN 当日納品区分=1 then 納品日7 ELSE 0 END)
			FROM M_配送基本
				WHERE 企業CD=@numKigyoCd
			AND 仕入先CD=@intShiiresakiCd
			AND 配送パターンCD = @intHaisoPatternCd
			GROUP BY 企業CD,仕入先CD,配送パターンCD
				
			IF @numNohinbi1_J IS NOT NULL
			BEGIN	/* 企業の発注情報と等しい場合、登録不要 */
				IF ((@numNohinbi1 = @numNohinbi1_J) AND (@numNohinbi2 = @numNohinbi2_J) AND (@numNohinbi3 = @numNohinbi3_J)
				AND (@numNohinbi4 = @numNohinbi4_J) AND (@numNohinbi5 = @numNohinbi5_J) AND (@numNohinbi6 = @numNohinbi6_J)
				AND (@numNohinbi7 = @numNohinbi7_J) AND (@numTodayNohinbi1 = @numTodayNohinbi1_J) AND (@numTodayNohinbi2 = @numTodayNohinbi2_J)
				AND (@numTodayNohinbi3 = @numTodayNohinbi3_J) AND (@numTodayNohinbi4 = @numTodayNohinbi4_J) AND (@numTodayNohinbi5 = @numTodayNohinbi5_J)
				AND (@numTodayNohinbi6 = @numTodayNohinbi6_J) AND (@numTodayNohinbi7 = @numTodayNohinbi7_J))
				BEGIN
					COMMIT TRANSACTION		/* コミット */
					RETURN 0	
				END
			END
			ELSE				
			BEGIN	/* 企業の発注情報が登録されていない場合、前日発注日の登録不要、但し配送パターン設定されている場合は例外 */
				IF ((@numTodayNohinbi1=0) AND (@numTodayNohinbi2=0) AND (@numTodayNohinbi3=0) AND (@numTodayNohinbi4=0)
				AND (@numTodayNohinbi5=0) AND (@numTodayNohinbi6=0) AND (@numTodayNohinbi7=0)) AND ((@numNohinbi1=7)
				AND (@numNohinbi2=1) AND (@numNohinbi3=2) AND (@numNohinbi4=3) AND (@numNohinbi5=4) AND (@numNohinbi6=5) AND (@numNohinbi7=6))
				AND @intHaisoPatternCd = 0
				BEGIN
					COMMIT TRANSACTION		/* コミット */
					RETURN 0	
				END
			END	
		END

/* del-sta 2007/06/12 by Abe */
		/* 追加（通常納品） */
/*		IF ((@numNohinbi1<>0) OR (@numNohinbi2<>0) OR (@numNohinbi3<>0) OR (@numNohinbi4<>0)
		OR (@numNohinbi5<>0) OR (@numNohinbi6<>0) OR (@numNohinbi7<>0))
		BEGIN
*/
/* del-end 2007/06/12 by Abe */
			INSERT INTO M_配送基本地区( 
				企業CD,仕入先CD,地区CD,当日納品区分
				,配送パターンCD
				,納品日1,納品日2,納品日3,納品日4,納品日5,納品日6,納品日7 
				,ﾕｰｻﾞID,更新日付
			)VALUES(
				@numKigyoCd,@intShiiresakiCd,@numWKKeyCd,0 
				,@intHaisoPatternCd
				,@numNohinbi1,@numNohinbi2,@numNohinbi3,@numNohinbi4,@numNohinbi5,@numNohinbi6,@numNohinbi7
				,@varUserID,@varSysDate
			)
			IF @@error <> 0 GOTO Error_RollBack
/* del-sta 2007/06/12 by Abe */
/*		END
*/
/* del-end 2007/06/12 by Abe */
		
		/* 追加（当日納品） */
		IF ((@numTodayNohinbi1<>0) OR (@numTodayNohinbi2<>0) OR (@numTodayNohinbi3<>0)
		OR (@numTodayNohinbi4<>0) OR (@numTodayNohinbi5<>0) OR (@numTodayNohinbi6<>0) OR (@numTodayNohinbi7<>0))
		BEGIN
			INSERT INTO M_配送基本地区( 
				企業CD,仕入先CD,地区CD,当日納品区分
				,配送パターンCD
				,納品日1,納品日2,納品日3,納品日4,納品日5,納品日6,納品日7 
				,ﾕｰｻﾞID,更新日付
			)VALUES(
				@numKigyoCd,@intShiiresakiCd,@numWKKeyCd,1 
				,@intHaisoPatternCd
				,@numTodayNohinbi1,@numTodayNohinbi2,@numTodayNohinbi3,@numTodayNohinbi4,@numTodayNohinbi5,@numTodayNohinbi6,@numTodayNohinbi7
				,@varUserID,@varSysDate
			)
			IF @@error <> 0 GOTO Error_RollBack

/* del-sta 2007/06/12 by Abe */
			/* 通常納品が登録されていない場合は、前日発注日を設定して更新 */
/*			IF ((@numNohinbi1=0) AND (@numNohinbi2=0) AND (@numNohinbi3=0) AND (@numNohinbi4=0)
			AND (@numNohinbi5=0) AND (@numNohinbi6=0) AND (@numNohinbi7=0))
			BEGIN
				INSERT INTO M_配送基本地区( 
					企業CD,仕入先CD,地区CD,当日納品区分
					,配送パターンCD
					,納品日1,納品日2,納品日3,納品日4,納品日5,納品日6,納品日7 
					,ﾕｰｻﾞID,更新日付
				)VALUES(
					@numKigyoCd,@intShiiresakiCd,@numWKKeyCd,0 
					,@intHaisoPatternCd
					,7,1,2,3,4,5,6
					,@varUserID,@varSysDate
				)
				IF @@error <> 0 GOTO Error_RollBack
			END
*/
/* del-sta 2007/06/12 by Abe */
		END
	END
	ELSE
	/*---M_配送基本店舗----------------------------------------------------------------------------------------------------------  */
	BEGIN
		/* 地区の発注情報取得*/
		IF ((@numNohinbi1<>0) OR (@numNohinbi2<>0) OR (@numNohinbi3<>0) OR (@numNohinbi4<>0) OR (@numNohinbi5<>0)
		OR (@numNohinbi6<>0) OR (@numNohinbi7<>0) OR (@numTodayNohinbi1<>0) OR (@numTodayNohinbi2<>0) OR (@numTodayNohinbi3<>0)
		OR (@numTodayNohinbi4<>0) OR (@numTodayNohinbi5<>0) OR (@numTodayNohinbi6<>0) OR (@numTodayNohinbi7<>0))
		BEGIN	
			/* 営業所CD取得 */
			SET @numChikuCd = NULL
			SELECT
				@numChikuCd = 営業所CD
			FROM
				M_仕入先営業所設定
			WHERE
				企業CD=@numKigyoCd
			AND 仕入先CD=@intShiiresakiCd
			AND 店舗CD=@numWKKeyCd

			/* 営業所が設定されている場合はM_配送基本地区を検索 */
			IF @numChikuCd IS NOT NULL
			BEGIN
				SET @numNohinbi1_J	 	= NULL		/* 納品日1 */
				SET @numNohinbi2_J	 	= NULL		/* 納品日2 */
				SET @numNohinbi3_J	 	= NULL		/* 納品日3 */
				SET @numNohinbi4_J	 	= NULL		/* 納品日4 */
				SET @numNohinbi5_J	 	= NULL		/* 納品日5 */
				SET @numNohinbi6_J	 	= NULL		/* 納品日6 */
				SET @numNohinbi7_J	 	= NULL		/* 納品日7 */
				SET @numTodayNohinbi1_J	= NULL		/* 当日納品日1 */
				SET @numTodayNohinbi2_J	= NULL		/* 当日納品日2 */
				SET @numTodayNohinbi3_J	= NULL		/* 当日納品日3 */
				SET @numTodayNohinbi4_J	= NULL		/* 当日納品日4 */
				SET @numTodayNohinbi5_J	= NULL		/* 当日納品日5 */
				SET @numTodayNohinbi6_J	= NULL		/* 当日納品日6 */
				SET @numTodayNohinbi7_J	= NULL		/* 当日納品日7 */
	
				SELECT 
					@numNohinbi1_J = SUM(CASE WHEN 当日納品区分=0 then 納品日1 ELSE 0 END)
					,@numNohinbi2_J = SUM(CASE WHEN 当日納品区分=0 then 納品日2 ELSE 0 END)
					,@numNohinbi3_J = SUM(CASE WHEN 当日納品区分=0 then 納品日3 ELSE 0 END)
					,@numNohinbi4_J = SUM(CASE WHEN 当日納品区分=0 then 納品日4 ELSE 0 END)
					,@numNohinbi5_J = SUM(CASE WHEN 当日納品区分=0 then 納品日5 ELSE 0 END)
					,@numNohinbi6_J = SUM(CASE WHEN 当日納品区分=0 then 納品日6 ELSE 0 END)
					,@numNohinbi7_J = SUM(CASE WHEN 当日納品区分=0 then 納品日7 ELSE 0 END)
					,@numTodayNohinbi1_J	= SUM(CASE WHEN 当日納品区分=1 then 納品日1 ELSE 0 END)
					,@numTodayNohinbi2_J	= SUM(CASE WHEN 当日納品区分=1 then 納品日2 ELSE 0 END)
					,@numTodayNohinbi3_J	= SUM(CASE WHEN 当日納品区分=1 then 納品日3 ELSE 0 END)
					,@numTodayNohinbi4_J	= SUM(CASE WHEN 当日納品区分=1 then 納品日4 ELSE 0 END)
					,@numTodayNohinbi5_J	= SUM(CASE WHEN 当日納品区分=1 then 納品日5 ELSE 0 END)
					,@numTodayNohinbi6_J	= SUM(CASE WHEN 当日納品区分=1 then 納品日6 ELSE 0 END)
					,@numTodayNohinbi7_J	= SUM(CASE WHEN 当日納品区分=1 then 納品日7 ELSE 0 END)
				FROM M_配送基本地区
				WHERE 企業CD=@numKigyoCd
				AND 仕入先CD=@intShiiresakiCd
				AND 地区CD=@numChikuCd
				AND 配送パターンCD = @intHaisoPatternCd
				GROUP BY 企業CD,仕入先CD,地区CD,配送パターンCD
					
				/* 地区の発注情報と等しい場合、登録不要 */
				IF @numNohinbi1_J IS NOT NULL
				BEGIN
					IF ((@numNohinbi1 = @numNohinbi1_J) AND (@numNohinbi2 = @numNohinbi2_J) AND (@numNohinbi3 = @numNohinbi3_J)
					AND (@numNohinbi4 = @numNohinbi4_J) AND (@numNohinbi5 = @numNohinbi5_J) AND (@numNohinbi6 = @numNohinbi6_J)
					AND (@numNohinbi7 = @numNohinbi7_J) AND (@numTodayNohinbi1 = @numTodayNohinbi1_J) AND (@numTodayNohinbi2 = @numTodayNohinbi2_J)
					AND (@numTodayNohinbi3 = @numTodayNohinbi3_J) AND (@numTodayNohinbi4 = @numTodayNohinbi4_J)
					AND (@numTodayNohinbi5 = @numTodayNohinbi5_J) AND (@numTodayNohinbi6 = @numTodayNohinbi6_J) AND (@numTodayNohinbi7 = @numTodayNohinbi7_J))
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

				/* M_配送基本を検索 */
				IF @intSrchFlg = 1
				BEGIN
					SET @numNohinbi1_J	 	= NULL		/* 納品日1 */
					SET @numNohinbi2_J	 	= NULL		/* 納品日2 */
					SET @numNohinbi3_J	 	= NULL		/* 納品日3 */
					SET @numNohinbi4_J	 	= NULL		/* 納品日4 */
					SET @numNohinbi5_J	 	= NULL		/* 納品日5 */
					SET @numNohinbi6_J	 	= NULL		/* 納品日6 */
					SET @numNohinbi7_J	 	= NULL		/* 納品日7 */
					SET @numTodayNohinbi1_J	= NULL		/* 当日納品日1 */
					SET @numTodayNohinbi2_J	= NULL		/* 当日納品日2 */
					SET @numTodayNohinbi3_J	= NULL		/* 当日納品日3 */
					SET @numTodayNohinbi4_J	= NULL		/* 当日納品日4 */
					SET @numTodayNohinbi5_J	= NULL		/* 当日納品日5 */
					SET @numTodayNohinbi6_J	= NULL		/* 当日納品日6 */
					SET @numTodayNohinbi7_J	= NULL		/* 当日納品日7 */
	
					SELECT 
						@numNohinbi1_J = SUM(CASE WHEN 当日納品区分=0 then 納品日1 ELSE 0 END)
						,@numNohinbi2_J = SUM(CASE WHEN 当日納品区分=0 then 納品日2 ELSE 0 END)
						,@numNohinbi3_J = SUM(CASE WHEN 当日納品区分=0 then 納品日3 ELSE 0 END)
						,@numNohinbi4_J = SUM(CASE WHEN 当日納品区分=0 then 納品日4 ELSE 0 END)
						,@numNohinbi5_J = SUM(CASE WHEN 当日納品区分=0 then 納品日5 ELSE 0 END)
						,@numNohinbi6_J = SUM(CASE WHEN 当日納品区分=0 then 納品日6 ELSE 0 END)
						,@numNohinbi7_J = SUM(CASE WHEN 当日納品区分=0 then 納品日7 ELSE 0 END)
						,@numTodayNohinbi1_J	= SUM(CASE WHEN 当日納品区分=1 then 納品日1 ELSE 0 END)
						,@numTodayNohinbi2_J	= SUM(CASE WHEN 当日納品区分=1 then 納品日2 ELSE 0 END)
						,@numTodayNohinbi3_J	= SUM(CASE WHEN 当日納品区分=1 then 納品日3 ELSE 0 END)
						,@numTodayNohinbi4_J	= SUM(CASE WHEN 当日納品区分=1 then 納品日4 ELSE 0 END)
						,@numTodayNohinbi5_J	= SUM(CASE WHEN 当日納品区分=1 then 納品日5 ELSE 0 END)
						,@numTodayNohinbi6_J	= SUM(CASE WHEN 当日納品区分=1 then 納品日6 ELSE 0 END)
						,@numTodayNohinbi7_J	= SUM(CASE WHEN 当日納品区分=1 then 納品日7 ELSE 0 END)
					FROM M_配送基本
					WHERE 企業CD=@numKigyoCd
					AND 仕入先CD=@intShiiresakiCd
					AND 配送パターンCD = @intHaisoPatternCd
					GROUP BY 企業CD,仕入先CD,配送パターンCD

					IF @numNohinbi1_J IS NOT NULL
					BEGIN	/* 企業の発注情報と等しい場合、登録不要 */
						IF ((@numNohinbi1 = @numNohinbi1_J) AND (@numNohinbi2 = @numNohinbi2_J) AND (@numNohinbi3 = @numNohinbi3_J)
						AND (@numNohinbi4 = @numNohinbi4_J) AND (@numNohinbi5 = @numNohinbi5_J) AND (@numNohinbi6 = @numNohinbi6_J)
						AND (@numNohinbi7 = @numNohinbi7_J) AND (@numTodayNohinbi1 = @numTodayNohinbi1_J) AND (@numTodayNohinbi2 = @numTodayNohinbi2_J)
						AND (@numTodayNohinbi3 = @numTodayNohinbi3_J) AND (@numTodayNohinbi4 = @numTodayNohinbi4_J)
						AND (@numTodayNohinbi5 = @numTodayNohinbi5_J) AND (@numTodayNohinbi6 = @numTodayNohinbi6_J)
						AND (@numTodayNohinbi7 = @numTodayNohinbi7_J))
						BEGIN
							COMMIT TRANSACTION		/* コミット */
							RETURN 0	
						END
					END
					ELSE				
					BEGIN	/* 企業の発注情報が登録されていない場合、前日発注日の登録不要。但し配送パターン設定されている場合は例外 */
						IF ((@numTodayNohinbi1=0) AND (@numTodayNohinbi2=0) AND (@numTodayNohinbi3=0) AND (@numTodayNohinbi4=0)
						AND (@numTodayNohinbi5=0) AND (@numTodayNohinbi6=0) AND (@numTodayNohinbi7=0)) AND ((@numNohinbi1=7)
						AND (@numNohinbi2=1) AND (@numNohinbi3=2) AND (@numNohinbi4=3) AND (@numNohinbi5=4) AND (@numNohinbi6=5) AND (@numNohinbi7=6))
						AND @intHaisoPatternCd = 0
						BEGIN
							COMMIT TRANSACTION		/* コミット */
							RETURN 0	
						END
					END	
				END				
		END	

/* del-sta 2007/06/12 by Abe */
		/* 追加（通常納品） */
/*		IF ((@numNohinbi1<>0) OR (@numNohinbi2<>0) OR (@numNohinbi3<>0) OR (@numNohinbi4<>0)
		OR (@numNohinbi5<>0) OR (@numNohinbi6<>0) OR (@numNohinbi7<>0))
		BEGIN
*/
/* del-end 2007/06/12 by Abe */
			INSERT INTO M_配送基本店舗( 
				企業CD,仕入先CD,店舗CD,当日納品区分
				,配送パターンCD
				,納品日1,納品日2,納品日3,納品日4,納品日5,納品日6,納品日7 
				,ﾕｰｻﾞID,更新日付
			)VALUES(
				@numKigyoCd,@intShiiresakiCd,@numWKKeyCd,0 
				,@intHaisoPatternCd
				,@numNohinbi1,@numNohinbi2,@numNohinbi3,@numNohinbi4,@numNohinbi5,@numNohinbi6,@numNohinbi7
				,@varUserID,@varSysDate
			)
		
			IF @@error <> 0 GOTO Error_RollBack
/* del-sta 2007/06/12 by Abe */
/*		END
*/
/* del-end 2007/06/12 by Abe */
	
		/* 追加（当日納品） */
		IF ((@numTodayNohinbi1<>0) OR (@numTodayNohinbi2<>0) OR (@numTodayNohinbi3<>0) OR (@numTodayNohinbi4<>0)
		OR (@numTodayNohinbi5<>0) OR (@numTodayNohinbi6<>0) OR (@numTodayNohinbi7<>0))
		BEGIN
			INSERT INTO M_配送基本店舗( 
				企業CD,仕入先CD,店舗CD,当日納品区分
				,配送パターンCD
				,納品日1,納品日2,納品日3,納品日4,納品日5,納品日6,納品日7 
				,ﾕｰｻﾞID,更新日付
			)VALUES(
				@numKigyoCd,@intShiiresakiCd,@numWKKeyCd,1 
				,@intHaisoPatternCd
				,@numTodayNohinbi1,@numTodayNohinbi2,@numTodayNohinbi3,@numTodayNohinbi4,@numTodayNohinbi5,@numTodayNohinbi6,@numTodayNohinbi7
				,@varUserID,@varSysDate
			)
			IF @@error <> 0 GOTO Error_RollBack

/* del-sta 2007/06/12 by Abe */
			/* 通常納品が登録されていない場合は、前日発注日を設定して更新 */
/*			IF ((@numNohinbi1=0) AND (@numNohinbi2=0) AND (@numNohinbi3=0) AND (@numNohinbi4=0)
			AND (@numNohinbi5=0) AND (@numNohinbi6=0) AND (@numNohinbi7=0))
			BEGIN
				INSERT INTO M_配送基本店舗( 
					企業CD,仕入先CD,店舗CD,当日納品区分
					,配送パターンCD
					,納品日1,納品日2,納品日3,納品日4,納品日5,納品日6,納品日7 
					,ﾕｰｻﾞID,更新日付
				)VALUES(
					@numKigyoCd,@intShiiresakiCd,@numWKKeyCd,0 
					,@intHaisoPatternCd
					,7,1,2,3,4,5,6
					,@varUserID,@varSysDate
				)
			
				IF @@error <> 0 GOTO Error_RollBack
			END
*/
/* del-end 2007/06/12 by Abe */
		END
	END

COMMIT TRANSACTION		/* コミット */
RETURN 0

/* エラー時処理 */
Error_RollBack:
	ROLLBACK TRANSACTION	/* ロールバック */


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

