if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_請求システム連携_請求書契約]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_請求システム連携_請求書契約]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO


CREATE PROCEDURE PM_請求システム連携_請求書契約
	@numUserKbn  numeric(1,0)				/* 利用者区分 */
	,@numKaisou1Cd numeric(8,0)				/* 階層1CD */
	,@numUketoriUserKbn numeric(1,0)		/* 受取利用者区分 */
	,@numUketoriKaisou1Cd numeric(8,0)		/* 受取階層1CD */
	,@numInsertFlg  numeric(1,0)		    /* 登録フラグ */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PM_請求システム連携_請求書契約
 *	機能概要	: 請求DB. M_請求書契約 に通常DBのマスタ設定を連携する
 *	引数		: numUserKbn			: 利用者区分
 *				: numKaisou1Cd			: 階層1CD 
 *				: numUketoriUserKbn		: 受取利用者区分
 *				: numUketoriKaisou1Cd	: 受取階層1CD
 *				: numInsertFlg		: 0：INSERTしない、1：INSERTする 
 *	戻値		: 
 *	備考		: 
 *	更新履歴	: Rev 23.1.30  V2A9-458 請求システムID発行・紐付け機能の開発（s-1203） by メーダーヴィ
 ************************************************************************/
	IF NOT EXISTS (SELECT * FROM aspitdbext2012.aspit_seikyu.dbo.M_請求階層1 WHERE M_請求階層1.階層1CD = @numKaisou1Cd AND M_請求階層1.利用者区分 = @numUserKbn) 
	OR NOT EXISTS(SELECT * FROM aspitdbext2012.aspit_seikyu.dbo.M_請求階層1 WHERE M_請求階層1.階層1CD = @numUketoriKaisou1Cd AND M_請求階層1.利用者区分 = @numUketoriUserKbn) 
		RETURN 0

	/*M_企業仕入先⇒M_請求書契約*/
	IF NOT EXISTS (	SELECT *
					FROM aspitdbext2012.aspit_seikyu.dbo.M_請求書契約 AS M_請求書契約
					WHERE M_請求書契約.利用者区分 = @numUserKbn AND M_請求書契約.階層1CD = @numKaisou1Cd AND M_請求書契約.受取先利用者区分 = @numUketoriUserKbn AND M_請求書契約.受取先階層1CD = @numUketoriKaisou1Cd)
	BEGIN
		IF @numInsertFlg = 1
		BEGIN
			INSERT INTO M_請求書契約(
				利用者区分, 
				階層1CD,
				受取先利用者区分, 
				受取先階層1CD,
				費用負担先, 
				登録ﾕｰｻﾞID, 
				登録日時,
				更新ﾕｰｻﾞID, 
				更新日時)
			SELECT
				2,
				仕入先CD,
				3,
				企業CD,
				0, 
				ﾕｰｻﾞID, 
				更新日付,
				ﾕｰｻﾞID, 
				更新日付
			FROM M_企業仕入先
			WHERE M_企業仕入先.仕入先CD = @numKaisou1Cd AND M_企業仕入先.企業CD = @numUketoriKaisou1Cd
		END
	END
END
GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
