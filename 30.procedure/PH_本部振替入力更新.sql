SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  PROCEDURE PH_本部振替入力更新
GO


CREATE PROCEDURE PH_本部振替入力更新
	 @KigyouCd int			/* 企業CD */
	,@HaisoCd int				/* 配送部門CD */
	,@ShokuzaiCd varchar(13)		/* 企業食材CD */
	,@Nohinbi varchar(10)		/* 納品日 */
	,@MeisaiData varchar(5000)		/* 店舗CD（4）・発注量（10）・発注金額（8）・ID（12） */
	,@MeisaiCnt int			/* 明細カウント */
	,@UserID varchar(8)			/* ﾕｰｻﾞｰID */


AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PH_本部振替入力更新
//  版数	: 001
//  機能概要	: 発注ファイルにデータ更新
//  引数	: 	@KigyouCd 		企業CD
			@HaisoCd 		配送部門CD
			@ShokuzaiCd		企業食材CD
			@Nohinbi		納品日
			@MeisaiData		店舗CD（4）・発注量（10）・発注金額（8）・ID（12）
			@MeisaiCnt		明細カウント
			@UserID		ﾕｰｻﾞｰID
//  戻り値	:
//  備考	:
//  更新履歴　: 2001/04/04 	Ver 001 by 大谷
//  更新履歴　: 2001/05/16 	食材CDのタイプ変更による修正  Ver 002 	by 大谷
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       	     */
/*------------------*/
DECLARE @numTenpoCd 	numeric(4,0)		/* 店舗CD */
DECLARE @numHacchuryo 	numeric(7,1)		/* 発注量 */
DECLARE @numKingaku 	numeric(10,0)		/* 発注金額 */
DECLARE @numID 		numeric(12,0)		/* ID */

DECLARE @numIdx int				/* ループカウンタ */
DECLARE @numStart int				/* 開始文字位置 */

DECLARE @numChkCd int				/* 該当データチェック用CD */
DECLARE @varSysDate varchar(19)			/* ｼｽﾃﾑ日付 */


/*------------------*/
/*       処理      	     */
/*------------------*/

BEGIN TRANSACTION	/* トランザクション */

SET @numIdx = 1
SET @numStart = 1
WHILE @numIdx <= @MeisaiCnt
BEGIN


	SET @numTenpoCd	=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart,4))		/* 店舗CD */
	SET @numHacchuryo=CONVERT(varchar,SUBSTRING(@MeisaiData,@numStart+4,10))		/* 発注量 */
	SET @numKingaku	=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart+14,8))	/* 発注金額 */
	SET @numID		=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart+22,12))	/* ID */


	/*  発注ファイル存在チェック  */
	SET @numChkCd = NULL
	SELECT 
		@numChkCd = 企業CD 
	FROM 
		H_発注F 
	WHERE 
		ID 	= @numID


	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')	
	
	IF @numChkCd IS NULL
		BEGIN

			/*  追加  */
			IF (@numHacchuryo<>'0000000.0') 
				BEGIN

					INSERT INTO 	H_発注F ( 
							企業CD, 
							店舗CD,
							部門CD,
							仕入先CD,
							営業所CD,
							二次店仕入先CD,
							本部配送部門CD,
							発注日,
							納品日,
							企業伝票番号,
							仕入先伝票番号,
							企業食材CD,
							発注数量,
							発注金額,
							発注締ﾌﾗｸﾞ,
							ﾕｰｻﾞID,
							更新日付 )
					VALUES 
			 				(@KigyouCd, 
							@numTenpoCd, 
							0, 
							0,
							0,
							0,
							@HaisoCd,
							SUBSTRING(@varSysDate,1,10),
							@Nohinbi,
							0, 
							0, 
							@ShokuzaiCd, 
							@numHacchuryo, 
							@numKingaku, 
							0, 
							@UserID, 
							@varSysDate)
			
			
					IF @@error <> 0 GOTO Error_RollBack
				END
		END
	ELSE
		BEGIN
			IF (@numHacchuryo='0000000.0') 
				BEGIN
					/*  削除  */
					DELETE FROM
						H_発注F
					WHERE
						ID 	= @numID
		
				END

			ELSE
				BEGIN
					/*  更新  */
					UPDATE
						H_発注F
					SET
						H_発注F.発注数量 	= @numHacchuryo,
						H_発注F.発注金額 	= @numKingaku,
						H_発注F.ﾕｰｻﾞID	= @UserID,
						H_発注F.更新日付 	= @varSysDate
						WHERE
							ID 	= @numID
				END

			IF @@error <> 0 GOTO Error_RollBack
		END



	
	SET @numIdx = @numIdx + 1
	SET @numStart =  @numStart + 34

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

