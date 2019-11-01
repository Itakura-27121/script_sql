SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO





DROP  PROCEDURE PH_本部振替入力確認
GO

CREATE PROCEDURE PH_本部振替入力確認
	 @MeisaiData varchar(5000)		/* ID（12）・更新日付（19） */
	,@MeisaiCnt int			/* 明細カウント */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PH_本部振替入力確認
//  版数	: 001
//  機能概要	: 発注ファイルの更新日付のチェック
//  引数	: 	@MeisaiData 		ID（12）・更新日付（19）
			@MeisaiCnt		明細カウント
//  戻り値	:
//  備考	:
//  更新履歴　: 2001/04/04 	Ver 001 by 大谷
//  更新履歴　: 2003/03/19 	Rev 3.3.19 by 藤田　旧バジョンより作成
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       	     */
/*------------------*/
DECLARE @numID 		numeric(12,0)		/* ID */
DECLARE @varUpDate	varchar(19)		/* 更新日付 */


DECLARE @numIdx 		int			/* ループカウンタ */
DECLARE @numStart 	int			/* 開始文字位置 */

DECLARE @varChkUpDate	varchar(19)		/* 確認チェック用更新日付 */

/*------------------*/
/*       処理      	     */
/*------------------*/

SET @numIdx = 1
SET @numStart = 1
WHILE @numIdx <= @MeisaiCnt
BEGIN

	SET @numID		=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart,12))	/* ID */
	SET @varUpDate 	= SUBSTRING(@MeisaiData,@numStart+12,19)			/* 更新日付 */


	IF (@numID <> 0) 
		BEGIN
			/*  発注ファイル存在チェック  */
			SET @varChkUpDate = NULL
			SELECT 
				@varChkUpDate = 更新日付 
			FROM 
				H_発注F 
			WHERE 
				ID 	= @numID
			
			IF (@varChkUpDate IS NOT NULL) and (@varUpDate<> @varChkUpDate)
				RETURN 100	
		END

	
	SET @numIdx = @numIdx + 1
	SET @numStart =  @numStart + 31

END




GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

