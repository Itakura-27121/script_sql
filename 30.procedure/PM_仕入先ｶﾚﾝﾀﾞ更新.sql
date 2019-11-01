if exists (select * from sysobjects where id = object_id('PM_仕入先ｶﾚﾝﾀﾞ更新') and sysstat & 0xf = 4)
	drop procedure PM_仕入先ｶﾚﾝﾀﾞ更新
GO

CREATE PROCEDURE PM_仕入先ｶﾚﾝﾀﾞ更新
	 @ShiiresakiCd int			/* 仕入先CD */
	,@MeisaiData varchar(1200)	/* 更新フェイズ(1)・営業所CD(8)・日付(10)・休日区分(1)・企業CD(8)・発注日(10)・納品日(10) （25件更新可能）*/
	,@MeisaiCnt int				/* 明細カウント */
	,@UserID varchar(8)			/* ユーザーＩＤ */
	,@UpdDate varchar(19)		/* システム日付 */

AS

/*------------------*/
/*       定義       */
/*------------------*/

DECLARE @numShiiresakiCd	numeric(8,0)		/* 仕入先CD */
DECLARE @numPhase	 		numeric(1,0)		/* 更新フェイズ */
DECLARE @numEigyoshoCd	 	numeric(8,0)		/* 営業所CD */
DECLARE @varHiduke	 		varchar(10)			/* 日付 */
DECLARE @numKyujituKbn	 	numeric(1,0)		/* 休日区分 */
DECLARE @numKigyoCd	 		numeric(8,0)		/* 企業CD */
DECLARE @varHacchu	 		varchar(10)			/* 発注日 */
DECLARE @varNouhin	 		varchar(10)			/* 納品日 */

DECLARE @numChkCd 	 		numeric(8,0)		/* 存在チェック用CD */
DECLARE @numIdx 			int					/* ループカウンタ */
DECLARE @numStart 			int					/* 開始文字位置 */

DECLARE @intError			int					/* ｴﾗｰｺｰﾄﾞ */
DECLARE @varSysDate			varchar(19)			/* ｼｽﾃﾑ日付 */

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

SET @numIdx = 1
SET @numStart = 1
WHILE @numIdx <= @MeisaiCnt
BEGIN

	SET @numPhase=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart,1))			/* 更新フェイズ */
	SET @numEigyoshoCd=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart+1,8))	/* 営業所CD */
	SET @varHiduke=CONVERT(varchar,SUBSTRING(@MeisaiData,@numStart+9,10))		/* 日付 */
	SET @numKyujituKbn=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart+19,1))	/* 休日区分 */
	SET @numKigyoCd=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart+20,8))		/* 企業CD */
	SET @varHacchu=CONVERT(varchar,SUBSTRING(@MeisaiData,@numStart+28,10))		/* 発注日 */
	SET @varNouhin=CONVERT(varchar,SUBSTRING(@MeisaiData,@numStart+38,10))		/* 納品日 */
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

	IF @numPhase >= 3	/*  削除時  */
		BEGIN
			SET @intError = 30				/* 実行番号のｾｯﾄ*/
			DELETE FROM M_仕入先ｶﾚﾝﾀﾞ
			WHERE 
				仕入先CD = @ShiiresakiCd AND
				営業所CD = @numEigyoshoCd AND
				日付 = @varHiduke AND
				休日区分 = @numKyujituKbn AND
				企業CD = @numKigyoCd
 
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
						日付 = @varHiduke AND
						休日区分 = @numKyujituKbn AND
						企業CD = @numKigyoCd
					
					IF @numChkCd IS NULL  /*  存在しない場合登録  */
						BEGIN
							SET @intError = 10				/* 実行番号のｾｯﾄ*/

							INSERT INTO M_仕入先ｶﾚﾝﾀﾞ ( 
								仕入先CD, 
								営業所CD, 
								日付, 
								休日区分, 
								企業CD,
								発注日, 
								納品日, 
								ﾕｰｻﾞID, 
								更新日付 )
							VALUES 
							   (@ShiiresakiCd, 
								@numEigyoshoCd , 
								@varHiduke , 
								@numKyujituKbn ,
								@numKigyoCd , 
								@varHacchu , 
								@varNouhin , 
								@UserID , 
								@UpdDate)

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
						日付 = @varHiduke AND
						休日区分 = @numKyujituKbn AND
						企業CD = @numKigyoCd
					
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
								更新日付 = @UpdDate
							WHERE 
								仕入先CD = @ShiiresakiCd AND
								営業所CD = @numEigyoshoCd AND
								日付 = @varHiduke AND
								休日区分 = @numKyujituKbn AND
								企業CD = @numKigyoCd
 
							/* エラー時処理*/
							IF @@error <> 0 RETURN @intError

						END
				END
		END

	SET @numIdx = @numIdx + 1
	SET @numStart =  @numStart + 48

END

/* 実行後処理*/
RETURN 0
