if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PH_本部発注入力確認]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PH_本部発注入力確認]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO




CREATE   PROCEDURE PH_本部発注入力確認
	 @MeisaiData varchar(5000)		/* ID（12）・更新日付（19） */
	,@MeisaiCnt int			/* 明細カウント */
 	,@KigyouCd int			/* 企業CD */
	,@ShiiresakiCd int			/* 仕入先CD */
	,@ShokuzaiCd varchar(13)		/* 企業食材CD */
	,@Nohinbi varchar(10)		/* 納品日 */
AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PH_本部発注入力確認
//  版数	: 001
//  機能概要	: 発注ファイルの更新日付のチェック
//  引数	: 	@MeisaiData 		ID（12）・更新日付（19）
			@MeisaiCnt		明細カウント
//  戻り値	:
//  備考	:
//  更新履歴　: 2001/04/04 	Ver 001 by 大谷
//  更新履歴　: 2002/07/04 	対象食材の発注締ﾌﾗｸﾞチェック  Ver 001 by 宮城
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       	     */
/*------------------*/
DECLARE @numID 		numeric(12,0)		/* ID */
DECLARE @varUpDate	varchar(19)		/* 更新日付 */
DECLARE @numTenpoCd 	numeric(4,0)		/* 店舗CD */

DECLARE @numIdx 		int			/* ループカウンタ */
DECLARE @numStart 	int			/* 開始文字位置 */

DECLARE @varChkUpDate	varchar(19)		/* 確認チェック用更新日付 */
DECLARE @intShimeFlg	int
/*------------------*/
/*       処理      	     */
/*------------------*/

SET @numIdx = 1
SET @numStart = 1
WHILE @numIdx <= @MeisaiCnt
BEGIN

	SET @numID		=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart,12))	/* ID */
	SET @varUpDate 	= SUBSTRING(@MeisaiData,@numStart+12,19)			/* 更新日付 */
	SET @numTenpoCd	=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart + 31,4))		/* 店舗CD */

	
	/*  発注ファイル存在チェック  */
	SET @varChkUpDate = NULL
	SET @intShimeFlg = NULL
	SELECT 
		@varChkUpDate = 更新日付 ,
		@intShimeFlg = 発注締ﾌﾗｸﾞ
	FROM 
		H_発注F 
	WHERE 
		(ID 	= @numID) OR
		(企業CD 		= @KigyouCd
		AND 仕入先CD 	= @ShiiresakiCd
		AND 店舗CD 		= @numTenpoCd
		AND 部門CD 		= 0
		AND 納品日 		= @Nohinbi
		AND 企業食材CD 	= @ShokuzaiCd
		AND 発注締ﾌﾗｸﾞ 	= 0)

	IF (@varChkUpDate IS NOT NULL) and (@varUpDate <> @varChkUpDate)
		RETURN 100	
	IF (@intShimeFlg IS NOT NULL) and (@intShimeFlg=1)
		RETURN 110
	

	
	SET @numIdx = @numIdx + 1
	SET @numStart =  @numStart + 35

END







GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

