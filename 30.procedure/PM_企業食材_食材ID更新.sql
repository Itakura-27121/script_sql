if exists (select * from sysobjects where id = object_id('dbo.PM_企業食材_食材ID更新') and sysstat & 0xf = 4)
	drop procedure dbo.PM_企業食材_食材ID更新
GO

CREATE PROCEDURE PM_企業食材_食材ID更新
	 @KigyoCd int									/* 企業CD */
	,@MeisaiData varchar(1050)						/* 企業食材CD(8)・新仕入先開始日(10)・旧食材ID(12)・新食材ID(12) 42×25件 */
	,@MeisaiCnt int									/* 明細カウント */
	,@UserID varchar(8)								/* ユーザーＩＤ */
AS

/*------------------*/
/*       定義       */
/*------------------*/
DECLARE @vcrSyokuzaiCd				varchar(13)		/* 企業食材CD */
DECLARE @vcrShiiresakiKaishibi	 	varchar(10)		/* 新仕入先開始日 */
DECLARE @numSyokuzaiID				numeric(12,0)	/* 旧食材ID */
DECLARE @numSyokuzaiID_New			numeric(12,0)	/* 新食材ID */

DECLARE @numChkCd 	 				numeric(8,0)	/* 存在チェック用CD */
DECLARE @numIdx 					int				/* ループカウンタ */
DECLARE @numStart 					int				/* 開始文字位置 */

DECLARE @intError					int				/* ｴﾗｰｺｰﾄﾞ */
DECLARE @vcrSysDate					varchar(19)		/* ｼｽﾃﾑ日付 */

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

/* 更新件数だけ繰り返す */
SET @numIdx = 1
SET @numStart = 1
WHILE @numIdx <= @MeisaiCnt
BEGIN
	SET @vcrSyokuzaiCd=CONVERT(varchar,CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart,13)))	/* 企業食材CD */
	SET @vcrShiiresakiKaishibi=CONVERT(varchar,SUBSTRING(@MeisaiData,@numStart+13,10))			/* 新仕入先開始日 */
	SET @numSyokuzaiID=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart+23,12))					/* 旧食材ID */
	SET @numSyokuzaiID_New=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart+35,12))				/* 新食材ID */
	SET @vcrSysDate=SUBSTRING(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),1,10)				/* SYSTEM日付取得 */

	/* M_業者企業食材存在ﾁｪｯｸ */

	/* 旧食材ID */
	SET @numChkCd = NULL
	SELECT 
		@numChkCd = 食材ID 
	FROM 
		M_業者企業食材 
	WHERE 
		食材ID = @numSyokuzaiID 

	IF @numChkCd IS NULL 
		RETURN 200

	/* 新食材ID */
	SET @numChkCd = NULL
	SELECT 
		@numChkCd = 食材ID 
	FROM 
		M_業者企業食材 
	WHERE 
		食材ID = @numSyokuzaiID_New 

	IF @numChkCd IS NULL 
		RETURN 300

	/*  更新処理  */
	BEGIN
		/* M_企業食材存在ﾁｪｯｸ */
		SET @numChkCd = NULL
		SELECT 
			@numChkCd = 企業食材CD 
		FROM 
			M_企業食材 
		WHERE 
			企業CD = @KigyoCd AND
			企業食材CD = @vcrSyokuzaiCd 
		
		/*  存在しない場合エラー  */
		IF @numChkCd IS NULL  
			RETURN 400
		ELSE
		/*  存在した場合更新  */		
			BEGIN
				SET @intError = 500			/* 実行番号のｾｯﾄ*/
				UPDATE 
					M_企業食材 
				SET 
					新仕入先開始日 = @vcrShiiresakiKaishibi, 
					旧食材ID = @numSyokuzaiID, 
					新食材ID = @numSyokuzaiID_New, 
					ﾕｰｻﾞID = @UserID, 
					更新日付 = @vcrSysDate
				WHERE 
					企業CD = @KigyoCd AND
					企業食材CD = @vcrSyokuzaiCd

				/* エラー時処理 */
				IF @@error <> 0 RETURN @intError		/* 	エラー番号を返す */
			END
	END

	SET @numIdx = @numIdx + 1
	SET @numStart =  @numStart + 42

END
	RETURN 0
