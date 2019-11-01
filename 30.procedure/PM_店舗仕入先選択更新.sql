if exists (select * from sysobjects where id = object_id('PM_店舗仕入先選択更新') and sysstat & 0xf = 4)
	drop procedure PM_店舗仕入先選択更新
GO

CREATE PROCEDURE PM_店舗仕入先選択更新
	 @KigyoCd int				/* 企業CD */
	,@TenpoCd int				/* 店舗CD */
	,@MeisaiData varchar(300)	/* 更新フェイズ(1)・仕入先CD(8)・優先順位(2)・自動検品区分(1) */
	,@MeisaiCnt int				/* 明細カウント */
	,@UserID varchar(8)			/* ユーザーＩＤ */

AS

/*------------------*/
/*       定義       */
/*------------------*/
DECLARE @numPhase	 		numeric(1,0)		/* 更新フェイズ */
DECLARE @numShiiresakiCd	numeric(8,0)		/* 仕入先CD */
DECLARE @numYusenjuni	 	numeric(2,0)		/* 優先順位 */
DECLARE @numJidoKenpinKbn	numeric(1,0)		/* 自動検品区分 */
DECLARE @varSysDate			varchar(19)			/* ｼｽﾃﾑ日付 */

DECLARE @numChkCd 	 		numeric(8,0)		/* 存在チェック用CD */
DECLARE @numIdx 			int					/* ループカウンタ */
DECLARE @numStart 			int					/* 開始文字位置 */

DECLARE @intError			int					/* ｴﾗｰｺｰﾄﾞ */

/*------------------*/
/*       処理      	*/
/*------------------*/

/* M_企業存在ﾁｪｯｸ */
SET @numChkCd = NULL
SELECT 
	@numChkCd = 企業CD 
FROM 
	M_企業 
WHERE 
	企業CD = @KigyoCd

IF @numChkCd IS NULL 
	RETURN 100


/* M_店舗存在ﾁｪｯｸ */
SET @numChkCd = NULL
SELECT 
	@numChkCd = 店舗CD 
FROM 
	M_店舗 
WHERE 
	企業CD = @KigyoCd AND
	店舗CD = @TenpoCd

IF @numChkCd IS NULL 
	RETURN 200


/* 更新件数だけ繰り返す */
SET @numIdx = 1
SET @numStart = 1
WHILE @numIdx <= @MeisaiCnt
BEGIN
	SET @numPhase=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart,1))				/* 更新フェイズ */
	SET @numShiiresakiCd=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart+1,8))		/* 仕入先CD */
	SET @numYusenjuni=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart+9,2))			/* 優先順位 */
	SET @numJidoKenpinKbn=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart+11,1))	/* 自動検品区分 */
	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')					/* SYSTEM日付取得 */

	/* M_企業仕入先存在ﾁｪｯｸ */
	SET @numChkCd = NULL
	SELECT 
		@numChkCd = 仕入先CD 
	FROM 
		M_企業仕入先 
	WHERE 
		企業CD = @KigyoCd AND
		仕入先CD = @numShiiresakiCd 
	
	IF @numChkCd IS NULL 
		RETURN 300


	IF @numPhase = 3	/*  削除時  */
		BEGIN
			SET @intError = 30			/* 実行番号のｾｯﾄ*/

			DELETE FROM M_店舗仕入先選択
			WHERE 
				仕入先CD = @numShiiresakiCd AND
				企業CD = @KigyoCd AND
				店舗CD = @TenpoCd 

			/* エラー時処理 */
			IF @@error <> 0 RETURN @intError		/* 	エラー番号を返す */
		END
	ELSE
		BEGIN
			IF @numPhase = 1   /*  登録時  */
				BEGIN
					/* M_店舗仕入先選択存在ﾁｪｯｸ */
					SET @numChkCd = NULL
					SELECT 
						@numChkCd = 仕入先CD 
					FROM 
						M_店舗仕入先選択
					WHERE 
						仕入先CD = @numShiiresakiCd AND
						企業CD = @KigyoCd AND
						店舗CD = @TenpoCd 
					
					print(@numShiiresakiCd)
					print(@KigyoCd)
					print(@TenpoCd)

					IF @numChkCd IS NULL  /*  存在しない場合登録  */
						BEGIN
							SET @intError = 10			/* 実行番号のｾｯﾄ*/

							INSERT INTO M_店舗仕入先選択 ( 
								仕入先CD, 
								企業CD, 
								店舗CD, 
								優先順位, 
								自動検品区分, 
								ﾕｰｻﾞID, 
								更新日付 )
							VALUES 
							   (@numShiiresakiCd, 
								@KigyoCd , 
								@TenpoCd , 
								@numYusenjuni , 
								@numJidoKenpinKbn , 
								@UserID , 
								@varSysDate)
		
							/* エラー時処理 */
							IF @@error <> 0 RETURN @intError		/* 	エラー番号を返す */
	
						END
					ELSE	/*  存在した場合エラー  */
						RETURN 400
				END
			ELSE	/*  更新時  */
				BEGIN
					/* M_店舗仕入先選択存在ﾁｪｯｸ */
					SET @numChkCd = NULL
					SELECT 
						@numChkCd = 仕入先CD 
					FROM 
						M_店舗仕入先選択 
					WHERE 
						仕入先CD = @numShiiresakiCd AND
						企業CD = @KigyoCd AND
						店舗CD = @TenpoCd 
					
					IF @numChkCd IS NULL  /*  存在しない場合エラー  */
						RETURN 500
					ELSE		/*  存在した場合更新  */
						BEGIN
							SET @intError = 20			/* 実行番号のｾｯﾄ*/

							UPDATE 
								M_店舗仕入先選択 
							SET 
								優先順位 = @numYusenjuni, 
								自動検品区分 = @numJidoKenpinKbn, 
								ﾕｰｻﾞID = @UserID, 
								更新日付 = @varSysDate
							WHERE 
								仕入先CD = @numShiiresakiCd AND
								企業CD = @KigyoCd AND
								店舗CD = @TenpoCd 

							/* エラー時処理 */
							IF @@error <> 0 RETURN @intError		/* 	エラー番号を返す */

						END
				END
		END

	SET @numIdx = @numIdx + 1
	SET @numStart =  @numStart + 12

END
	RETURN 0
