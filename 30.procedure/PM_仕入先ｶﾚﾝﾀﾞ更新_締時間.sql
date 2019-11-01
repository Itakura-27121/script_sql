if exists (select * from sysobjects where id = object_id('PM_仕入先ｶﾚﾝﾀﾞ更新_締時間') and sysstat & 0xf = 4)
	drop procedure PM_仕入先ｶﾚﾝﾀﾞ更新_締時間
GO

CREATE PROCEDURE PM_仕入先ｶﾚﾝﾀﾞ更新_締時間
	 @ShiiresakiCd int			/* 仕入先CD */
	,@MeisaiData varchar(52)	/* 更新フェイズ(1)・営業所CD(8)・日付(10)・休日区分(1)・企業CD(8)・店舗CD(4)・発注日(10)・納品日(10) */
	,@UserID varchar(8)			/* ユーザーＩＤ */
	,@HaisoPatternCd	int		/* 配送パターンCD */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PM_仕入先ｶﾚﾝﾀﾞ更新_締時間
//  版数		: 002
//  機能概要	: 仕入先ｶﾚﾝﾀﾞ更新
//  引数		: @ShiiresakiCd 	仕入先CD
//				: @MeisaiData	 	明細データ
//				: @UserID	 		ﾕｰｻﾞID
//  戻り値		:
//  備考		:
//  更新履歴　	: 2002/06/10	 Rev 1.0.0 by 中本
//              : 2005/07/20     Rev5.7.15 配送パターン追加対応 by 安倍
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       */
/*------------------*/

DECLARE @numShiiresakiCd	numeric(8,0)		/* 仕入先CD */
DECLARE @numPhase	 		numeric(1,0)		/* 更新フェイズ */
DECLARE @numEigyoshoCd	 	numeric(8,0)		/* 営業所CD */
DECLARE @varHiduke	 		varchar(10)			/* 日付 */
DECLARE @numKyujituKbn	 	numeric(1,0)		/* 休日区分 */
DECLARE @numKigyoCd	 		numeric(8,0)		/* 企業CD */
DECLARE @numTenpoCd	 		numeric(4,0)		/* 店舗CD */
DECLARE @varHacchu	 		varchar(10)			/* 発注日 */
DECLARE @varNouhin	 		varchar(10)			/* 納品日 */

DECLARE @numChkCd 	 		numeric(8,0)		/* 存在チェック用CD */
DECLARE @numIdx 			int					/* ループカウンタ */
DECLARE @numStart 			int					/* 開始文字位置 */

DECLARE @intError			int					/* ｴﾗｰｺｰﾄﾞ */
DECLARE @varSysDate			varchar(19)			/* ｼｽﾃﾑ日付 */
DECLARE @varSQL				varchar(1000)		/* SQL */

/*------------------*/
/*       処理      	*/
/*------------------*/

/* M_仕入先存在ﾁｪｯｸ */
SET @numChkCd = NULL
SELECT 
	@numChkCd = 仕入先CD 
FROM 
	M_仕入先 
WHERE 
	仕入先CD = @ShiiresakiCd

IF @numChkCd IS NULL 
	RETURN 100

SET @numStart = 1

SET @numPhase=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart,1))			/* 更新フェイズ */
SET @numEigyoshoCd=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart+1,8))	/* 営業所CD */
SET @varHiduke=CONVERT(varchar,SUBSTRING(@MeisaiData,@numStart+9,10))		/* 日付 */
SET @numKyujituKbn=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart+19,1))	/* 休日区分 */
SET @numKigyoCd=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart+20,8))		/* 企業CD */
SET @numTenpoCd=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart+28,4))		/* 店舗CD */
SET @varHacchu=CONVERT(varchar,SUBSTRING(@MeisaiData,@numStart+32,10))		/* 発注日 */
SET @varNouhin=CONVERT(varchar,SUBSTRING(@MeisaiData,@numStart+42,10))		/* 納品日 */
SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')				/* SYSTEM日付取得 */

/* M_仕入先営業所存在ﾁｪｯｸ */
IF @numEigyoshoCd <> 0		/* 全営業所(:0)のときはチェック不要 */
BEGIN 
	SET @numChkCd = NULL
	SELECT 
		@numChkCd = 営業所CD 
	FROM 
		M_仕入先営業所 
	WHERE 
		仕入先CD = @ShiiresakiCd AND 営業所CD = @numEigyoshoCd
	
	IF @numChkCd IS NULL 
		RETURN 200
END

/* M_企業選択存在ﾁｪｯｸ */
IF @numKigyoCd <> 0		/* 全企業(:0)のときはチェック不要 */
BEGIN 
	SET @numChkCd = NULL
	SELECT 
		@numChkCd = 企業CD 
	FROM 
		M_企業選択 
	WHERE 
		仕入先CD = @ShiiresakiCd AND 企業CD = @numKigyoCd
	
	IF @numChkCd IS NULL 
		RETURN 500
END

/* データ重複チェック */
IF @numPhase = 1 AND @numTenpoCd = 0 /*  登録時  */
BEGIN
	SET @numChkCd = NULL
	SET @varSQL = 'DECLARE csrJufuku CURSOR FOR ' + 
				  'SELECT 仕入先CD FROM M_仕入先ｶﾚﾝﾀﾞ ' +  
				  'WHERE 仕入先CD = ' + CONVERT(varchar,@ShiiresakiCd) + ' AND '  
	SET @varSQL = @varSQL + ' 配送パターンCD = ' + CONVERT(varchar, @HaisoPatternCd) + ' AND '
	IF @numEigyoshoCd <> 0
		SET @varSQL = @varSQL + ' (営業所CD = ' + CONVERT(varchar,@numEigyoshoCd) + ' OR 営業所CD = 0) AND '

	SET @varSQL = @varSQL + ' 日付 = ' + '''' + @varHiduke + '''' + ' AND ' + '休日区分 = ' + CONVERT(varchar,@numKyujituKbn)
	IF @numKigyoCd  <> 0 
		SET @varSQL = @varSQL + ' AND (企業CD = ' + CONVERT(varchar,@numKigyoCd) + ' OR 企業CD = 0) '

	SET @varSQL = @varSQL + ' AND 店舗CD=0'

	EXECUTE(@varSQL)
	
	OPEN csrJufuku
	FETCH NEXT FROM csrJufuku INTO @numChkCd
	
	IF  @@FETCH_STATUS <> -1 /* データが存在するか？ */
	BEGIN
		Close csrJufuku
		DEALLOCATE csrJufuku
		IF @numEigyoshoCd = 0
			RETURN 600
		ELSE
		 	RETURN 700
	END

	Close csrJufuku
	DEALLOCATE csrJufuku
END


IF @numPhase >= 3	/*  削除時  */
	BEGIN
		SET @intError = 30				/* 実行番号のｾｯﾄ*/
		DELETE FROM M_仕入先ｶﾚﾝﾀﾞ
		WHERE 
			仕入先CD = @ShiiresakiCd AND
			営業所CD = @numEigyoshoCd AND
			店舗CD = @numTenpoCd AND
			日付 = @varHiduke AND
			休日区分 = @numKyujituKbn AND
			企業CD = @numKigyoCd
			AND 配送パターンCD = @HaisoPatternCd
 
		/* エラー時処理*/
		IF @@error <> 0 RETURN @intError

	END
ELSE
	BEGIN
		IF @numPhase = 1   /*  登録時  */
			BEGIN
				/* M_仕入先ｶﾚﾝﾀﾞ存在ﾁｪｯｸ */
				SET @numChkCd = NULL
				SELECT 
					@numChkCd = 仕入先CD 
				FROM 
					M_仕入先ｶﾚﾝﾀﾞ 
				WHERE 
					仕入先CD = @ShiiresakiCd AND
					営業所CD = @numEigyoshoCd AND
					店舗CD = @numTenpoCd AND
					日付 = @varHiduke AND
					休日区分 = @numKyujituKbn AND
					企業CD = @numKigyoCd
					AND 配送パターンCD = @HaisoPatternCd
				
				IF @numChkCd IS NULL  /*  存在しない場合登録  */
					BEGIN
						SET @intError = 10				/* 実行番号のｾｯﾄ*/

						INSERT INTO M_仕入先ｶﾚﾝﾀﾞ ( 
							仕入先CD, 
							営業所CD, 
							店舗CD,
							日付, 
							休日区分, 
							企業CD,
							配送パターンCD,
							発注日, 
							納品日, 
							ﾕｰｻﾞID, 
							更新日付 )
						VALUES 
						   (@ShiiresakiCd, 
							@numEigyoshoCd ,
							@numTenpoCd, 
							@varHiduke , 
							@numKyujituKbn ,
							@numKigyoCd , 
							@HaisoPatternCd,
							@varHacchu , 
							@varNouhin , 
							@UserID , 
							@varSysDate)

						/* エラー時処理*/
						IF @@error <> 0 RETURN @intError

					END
				ELSE	/*  存在した場合エラー  */
					RETURN 400
			END
		ELSE	/*  更新時  */
			BEGIN
				/* M_仕入先ｶﾚﾝﾀﾞ存在ﾁｪｯｸ */
				SET @numChkCd = NULL
				SELECT 
					@numChkCd = 仕入先CD 
				FROM 
					M_仕入先ｶﾚﾝﾀﾞ 
				WHERE 
					仕入先CD = @ShiiresakiCd AND
					営業所CD = @numEigyoshoCd AND
					店舗CD = @numTenpoCd AND
					日付 = @varHiduke AND
					休日区分 = @numKyujituKbn AND
					企業CD = @numKigyoCd
					AND 配送パターンCD = @HaisoPatternCd
				
				IF @numChkCd IS NULL  /*  存在しない場合エラー  */
					RETURN 300
				ELSE		/*  存在した場合更新  */
					BEGIN
						SET @intError = 20				/* 実行番号のｾｯﾄ*/

						UPDATE 
							M_仕入先ｶﾚﾝﾀﾞ 
						SET 
							発注日 = @varHacchu, 
							納品日 = @varNouhin, 
							ﾕｰｻﾞID = @UserID, 
							更新日付 = @varSysDate
						WHERE 
							仕入先CD = @ShiiresakiCd AND
							営業所CD = @numEigyoshoCd AND
							店舗CD = @numTenpoCd AND
							日付 = @varHiduke AND
							休日区分 = @numKyujituKbn AND
							企業CD = @numKigyoCd
							AND 配送パターンCD = @HaisoPatternCd
 
						/* エラー時処理*/
						IF @@error <> 0 RETURN @intError

					END
			END
	END

/* 実行後処理*/
RETURN 0
