SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO





ALTER      PROCEDURE PM_発注締時間更新_日毎
	 @intShiiresakiCd 	int				/* 仕入先CD */
	,@varMeisaiData 	varchar(38)		/* 更新ﾌﾗｸﾞ（1:登録 2:更新 3:削除）(1)・企業CD（8）・店舗CD(4)・営業所CD（4）・発注日（10）・発注締時間（5）・当日発注締時間（5）・当日発注締時間更新ﾌﾗｸﾞ*/
	,@varUserID 		varchar(8)		/* ユーザーＩＤ */
	,@HaisoPatternCd	int				/* 配送パターンCD */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PM_発注締時間更新_日毎
//  版数		: 002
//  機能概要	: M_発注締時間にデータ更新
//  引数		: @intShiiresakiCd 	仕入先CD
//				  @varMeisaiData 	更新ﾌﾗｸﾞ（1:登録 2:更新 3:削除）(1)・企業CD（8）・店舗CD(4)・営業所CD（4）・発注日（10）・発注締時間（5）・当日発注締時間（5）・当日発注締時間更新ﾌﾗｸﾞ
//				  @varUserID 		ユーザーＩＤ
//              : @HaisoPatternCd	配送パターンCD
//  戻り値		:
//  備考		:
//  更新履歴　	: 2002/06/10	 Rev 1.0.0 by 中本
//              : 2005/07/21     Rev 5.7.15 by 安倍 配送パターン追加対応
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       */
/*------------------*/
DECLARE @intUpdFlg	 		int				/* 更新ﾌﾗｸﾞ */
DECLARE @numKigyoCd	 	 	numeric(8,0)	/* 企業CD */
DECLARE @numTenpoCd	 	 	numeric(4,0)	/* 店舗CD */
DECLARE @numEigyoshoCd	 	numeric(4,0)	/* 営業所CD */
DECLARE @strHacchubi	 	varchar(10)		/* 発注日CD */
DECLARE @intNohinKbn	 	int				/* 納品区分 */
DECLARE @strShimeTime	 	varchar(5)		/* 発注締時間 */
DECLARE @strTodayShimeTime	varchar(5)		/* 当日発注締時間 */

DECLARE @numChkCd 	 		numeric(8,0)	/* 存在チェック用CD */
DECLARE @numIdx 			int				/* ループカウンタ */
DECLARE @numStart 			int				/* 開始文字位置 */
DECLARE @varSysDate 		varchar(19)		/* ｼｽﾃﾑ日付 */
DECLARE @vcrSQL 			varchar(2000)	/* SQL */
DECLARE @intIdx				int				/* ﾙｰﾌﾟｶｳﾝﾀ */
DECLARE @intTodayUpdFlg		int

/*------------------*/
/*       処理      	*/
/*------------------*/
SET @numStart = 1

SET @intUpdFlg		=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart,1))				/* 更新ﾌﾗｸﾞ */
SET @numKigyoCd		=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+1,8))			/* 企業CD */
SET @numTenpoCd		=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+9,4))			/* 店舗CD */
SET @numEigyoshoCd	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+13,4))			/* 営業所CD */
SET @strHacchubi	=CONVERT(varchar,SUBSTRING(@varMeisaiData,@numStart+17,10))		/* 発注日CD */
SET @strShimeTime	=CONVERT(varchar,SUBSTRING(@varMeisaiData,@numStart+27,5))		/* 発注締時間 */
SET @strTodayShimeTime	=CONVERT(varchar,SUBSTRING(@varMeisaiData,@numStart+32,5))	/* 発注締時間 */
SET @intTodayUpdFlg	=CONVERT(varchar,SUBSTRING(@varMeisaiData,@numStart+37,1))		/* 当日発注締時間更新ﾌﾗｸﾞ */

SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

BEGIN TRANSACTION	/* トランザクション */

IF @intUpdFlg <> 3
BEGIN

	/* M_企業選択存在ﾁｪｯｸ */
	IF @numKigyoCd <> 0
	BEGIN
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
	END

	/* 仕入先営業所マスタ存在チェック */
	IF @numEigyoshoCd <> 0
	BEGIN
		SET @numChkCd = NULL
		SELECT 
			@numChkCd = 営業所CD 
		FROM 
			M_仕入先営業所 
		WHERE
			仕入先CD = @intShiiresakiCd  
		   AND 営業所CD = @numEigyoshoCd
		
		IF @numChkCd IS NULL 
		BEGIN
			ROLLBACK TRANSACTION	/* ロールバック */
			RETURN 200
		END
	END

	/* 店舗マスタ存在チェック */
	IF @numTenpoCd <> 0
	BEGIN
		/* M_店舗存在ﾁｪｯｸ */
		SET @numChkCd = NULL
		SELECT 
			@numChkCd = 店舗CD 
		FROM 
			M_店舗 
		WHERE
			企業CD = @numKigyoCd  
		   AND 店舗CD = @numTenpoCd
		
		IF @numChkCd IS NULL 
		BEGIN
			ROLLBACK TRANSACTION	/* ロールバック */
			RETURN 200
		END
	END

	/* 当日納品時、登録可能ﾁｪｯｸ */
	IF @intUpdFlg = 1
	BEGIN
		EXEC @intTodayUpdFlg = PM_当日納品区分取得 
	 						   @intShiiresakiCd,@numKigyoCd,@numTenpoCd,@numEigyoshoCd,@strHacchubi,@HaisoPatternCd
	END

END

	/* 削除 */
	DELETE	
	FROM	
		M_発注締時間
	WHERE 
		企業CD			= @numKigyoCd  
        AND 店舗CD 		= @numTenpoCd
	    AND 仕入先CD	= @intShiiresakiCd
	    AND 営業所CD 	= @numEigyoshoCd
        AND 発注曜日 	= 0
        AND 発注日 		= @strHacchubi
		AND 配送パターンCD = @HaisoPatternCd

	IF @@error <> 0 GOTO Error_RollBack

IF @intUpdFlg <> 3
BEGIN

	/* 通常発注締時間登録 */
	SET @vcrSQL = 'INSERT INTO M_発注締時間(' +  
				  '企業CD,店舗CD,仕入先CD,営業所CD,発注曜日,発注日,当日納品区分,発注締時間' + 
				  ',配送パターンCD' +
				  ',ﾕｰｻﾞID,更新日付' + 
				  ')VALUES(' + 
				  CONVERT(varchar,@numKigyoCd) + 
				  ',' + CONVERT(varchar,@numTenpoCd) + 
				  ',' + CONVERT(varchar,@intShiiresakiCd) + 
		  		  ',' + CONVERT(varchar,@numEigyoshoCd) + 
				  ',0' + 
				  ',' + '''' + @strHacchubi + '''' + 
				  ',0' + 
				  ',' + '''' + @strShimeTime + '''' + 
				  ','  + CONVERT(varchar,@HaisoPatternCd) +
				  ',' + '''' + @varUserID + '''' + 	
				  ',' + '''' + @varSysDate + '''' + ')'	
 
	/* 更新実行 */
	EXECUTE(@vcrSQL) 
	IF @@error <> 0 GOTO Error_RollBack

/* upd-sta 2005/09/20 by H.Abe */
	/* 当日発注でかつ当日発注締時間が設定されているならば締時間登録 */
	IF @intTodayUpdFlg<>0 And @strTodayShimeTime <> ''
	/* 当日発注締時間登録 */
/* 	IF @intTodayUpdFlg<>0 */
/* upd-end 2005/09/20 by H.Abe */
	BEGIN
		SET @vcrSQL = 'INSERT INTO M_発注締時間(' +  
					  '企業CD,店舗CD,仕入先CD,営業所CD,発注曜日,発注日,当日納品区分,発注締時間' + 
				  	  ',配送パターンCD' +
					  ',ﾕｰｻﾞID,更新日付' + 
					  ')VALUES(' + 
					  CONVERT(varchar,@numKigyoCd) + 
					  ',' + CONVERT(varchar,@numTenpoCd) + 
					  ',' + CONVERT(varchar,@intShiiresakiCd) + 
			  		  ',' + CONVERT(varchar,@numEigyoshoCd) + 
					  ',0' + 
					  ',' + '''' + @strHacchubi + '''' + 
					  ',1' +
					  ',' + '''' + @strTodayShimeTime + '''' +  
			          ',' + CONVERT(varchar,@HaisoPatternCd) +
					  ',' + '''' + @varUserID + '''' + 	
					  ',' + '''' + @varSysDate + '''' + ')'	
 
		/* 更新実行 */
		EXECUTE(@vcrSQL) 

		IF @@error <> 0 GOTO Error_RollBack
	END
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

