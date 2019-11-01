SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO



DROP  PROCEDURE PM_配送基本地区更新
GO








CREATE  PROCEDURE PM_配送基本地区更新
	 @intShiiresakiCd int					/* 仕入先CD */
	,@intKigyoCd int					/* 企業CD */
	,@varMeisaiData varchar(400)			/* 地区CD（4）・納品日1～7（1）・更新フェイズ（1) */
	,@intMeisaiCnt int					/* 明細カウント */
	,@varUserID varchar(8)				/* ユーザーＩＤ */



AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PM_配送基本地区更新
//  版数	: 001
//  機能概要	:  M_配送基本地区にデータ更新
//  引数	:@intShiiresakiCd 	仕入先CD
		@intKigyoCd 		企業CD
		@varMeisaiData 	地区CD（4）・納品日1～7（1）・更新フェイズ（1)
		@intMeisaiCnt 	明細ｶｳﾝﾄ
		@varUserID 		ユーザーＩＤ
//  戻り値	:
//  備考	:
//  更新履歴　: 2001/03/01	 Ver 001 by 大谷
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON


/*------------------*/
/*       定義       	     */
/*------------------*/

DECLARE @numTikuCd	 numeric(13,0)			/* 地区CD */
DECLARE @numNohinbi1	 numeric(1,0)				/* 納品日1 */
DECLARE @numNohinbi2	 numeric(1,0)				/* 納品日2 */
DECLARE @numNohinbi3	 numeric(1,0)				/* 納品日3 */
DECLARE @numNohinbi4	 numeric(1,0)				/* 納品日4 */
DECLARE @numNohinbi5	 numeric(1,0)				/* 納品日5 */
DECLARE @numNohinbi6	 numeric(1,0)				/* 納品日6 */
DECLARE @numNohinbi7	 numeric(1,0)				/* 納品日7 */
DECLARE @numPhase	 numeric(1,0)				/* 更新フェイズ */

DECLARE @numChkCd 	 numeric(8,0)				/* 存在チェック用CD */
DECLARE @numIdx int						/* ループカウンタ */
DECLARE @numStart int						/* 開始文字位置 */
DECLARE @varSysDate varchar(19)					/* ｼｽﾃﾑ日付 */


/*------------------*/
/*       処理      	    */
/*------------------*/

/* M_企業存在ﾁｪｯｸ */
SET @numChkCd = NULL
SELECT 
	@numChkCd = 企業CD 
FROM 
	M_企業 
WHERE 
	企業CD = @intKigyoCd

IF @numChkCd IS NULL 
	RETURN 100

BEGIN TRANSACTION	/* トランザクション */

SET @numIdx = 1
SET @numStart = 1
WHILE @numIdx <= @intMeisaiCnt
BEGIN

	SET @numTikuCd	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart,4))		/* 地区CD */
	SET @numNohinbi1	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+4,1))		/* 納品日1 */
	SET @numNohinbi2	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+5,1))		/* 納品日2 */
	SET @numNohinbi3	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+6,1))		/* 納品日3 */
	SET @numNohinbi4	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+7,1))		/* 納品日4 */
	SET @numNohinbi5	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+8,1))		/* 納品日5 */
	SET @numNohinbi6	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+9,1))		/* 納品日6 */
	SET @numNohinbi7	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+10,1))		/* 納品日7 */
	SET @numPhase	=CONVERT(int,SUBSTRING(@varMeisaiData,@numStart+11,1))		/* 更新フェイズ */

	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

	/* M_地区存在ﾁｪｯｸ */
	SET @numChkCd = NULL
	SELECT 
		@numChkCd = 地区CD 
	FROM 
		M_地区 
	WHERE
		企業CD = @intKigyoCd  
	   AND 地区CD = @numTikuCd
	
	IF @numChkCd IS NULL 
	BEGIN
		ROLLBACK TRANSACTION	/* ロールバック */
		RETURN 200
	END
	
	/* 削除 */
	DELETE
	FROM
		M_配送基本地区
	WHERE 
		企業CD	= @intKigyoCd  
	   AND 仕入先CD	= @intShiiresakiCd
	   AND 地区CD	= @numTikuCd

	IF @@error <> 0 GOTO Error_RollBack

	IF ((@numPhase = 1) OR (@numPhase = 2)) AND ((@numNohinbi1<>0) OR (@numNohinbi2<>0) OR (@numNohinbi3<>0) OR (@numNohinbi4<>0) OR (@numNohinbi5<>0) OR (@numNohinbi6<>0) OR (@numNohinbi7<>0))
	BEGIN
	/* 追加 */
		INSERT INTO 	M_配送基本地区 (
				企業CD, 
				仕入先CD, 
				地区CD,
				納品日1, 
				納品日2,
				納品日3,
				納品日4,
				納品日5,
				納品日6,
				納品日7, 
				ﾕｰｻﾞID, 
				更新日付 )
		VALUES 
 				(@intKigyoCd, 
				@intShiiresakiCd , 
				@numTikuCd , 
				@numNohinbi1 , 
				@numNohinbi2 ,
				@numNohinbi3 ,
				@numNohinbi4 ,
				@numNohinbi5 ,
				@numNohinbi6 ,
				@numNohinbi7 ,
				@varUserID , 
				@varSysDate)


		IF @@error <> 0 GOTO Error_RollBack

	END



	SET @numIdx = @numIdx + 1
	SET @numStart =  @numStart + 12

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

