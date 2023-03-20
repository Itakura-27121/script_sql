if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_請求システム連携_請求階層3]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_請求システム連携_請求階層3]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO


CREATE PROCEDURE PM_請求システム連携_請求階層3
	@numUserKbn  numeric(1,0)			/* 利用者区分 */
	,@numKaisou1Cd numeric(8,0)			/* 階層1CD */
	,@numKaisou2Cd numeric(8,0)			/* 階層2CD */
	,@numKaisou3Cd numeric(8,0)			/* 階層3CD */
	,@numInsertFlg  numeric(1,0)		/* 登録フラグ */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PM_請求システム連携_請求階層3
 *	機能概要	: 請求DB. M_請求階層2 に通常DBのマスタ設定を連携する
 *	引数		: numUserKbn		: 利用者区分
 *				: numKaisou1Cd		: 階層1CD 
 *				: numKaisou2Cd		: 階層2CD 
 *				: numKaisou3Cd		: 階層3CD 
 *				: numInsertFlg		: 0：INSERTしない、1：INSERTする 
 *	戻値		: 
 *	備考		: 
 *	更新履歴	: Rev 23.1.30  V2A9-458 請求システムID発行・紐付け機能の開発（s-1203） by メーダーヴィ
 ************************************************************************/
	IF  NOT EXISTS (SELECT * FROM M_請求階層1 WHERE M_請求階層1.階層1CD = @numKaisou1Cd AND M_請求階層1.利用者区分 =@numUserKbn)
		RETURN 0

	/*M_部門⇒M_請求階層3*/
	IF EXISTS (	SELECT *
				FROM M_請求階層3
				WHERE M_請求階層3.階層1CD = @numKaisou1Cd AND M_請求階層3.階層2CD = @numKaisou2Cd AND M_請求階層3.階層3CD = @numKaisou3Cd AND M_請求階層3.利用者区分 = @numUserKbn)
	BEGIN
		UPDATE M_請求階層3
		SET 
			名称 = M_部門.部門名称, 
			略称 = LEFT(部門名称, 30), 
			ｶﾅ名称 = M_部門.部門ｶﾅ名称,    
			更新ﾕｰｻﾞID = M_部門.ﾕｰｻﾞID, 
			更新日時 = M_部門.更新日付
		FROM M_部門
		INNER JOIN
		M_請求階層3
		ON M_部門.企業CD = M_請求階層3.階層1CD AND M_部門.店舗CD=M_請求階層3.階層2CD AND M_部門.部門CD=M_請求階層3.階層3CD
		WHERE M_請求階層3.階層1CD = @numKaisou1Cd AND M_請求階層3.階層2CD = @numKaisou2Cd AND M_請求階層3.階層3CD = @numKaisou3Cd AND M_請求階層3.利用者区分 = @numUserKbn
	END
	ELSE
	BEGIN
		IF @numInsertFlg = 1
		BEGIN
			INSERT INTO M_請求階層3(
				利用者区分, 
				階層1CD,
				階層2CD, 
				階層3CD,
				企業参照階層, 
				名称, 
				略称, 
				ｶﾅ名称, 
				住所情報参照階層, 
				銀行情報参照階層, 
				銀行CD, 
				銀行名, 
				銀行支店CD,
				銀行支店名, 
				口座種別,  
				口座番号, 
				口座名,   
				登録ﾕｰｻﾞID, 
				登録日時,
				更新ﾕｰｻﾞID, 
				更新日時)
			SELECT
				3,
				企業CD,
				店舗CD,
				部門CD,
				3, 
				部門名称,
				LEFT(部門名称, 30), 
				部門ｶﾅ名称, 
				2, 
				3,
				(SELECT 取引銀行CD FROM M_企業 WHERE 企業CD = M_部門.企業CD), 
				(SELECT 銀行名 FROM M_銀行, M_企業 WHERE 銀行CD = M_企業.取引銀行CD AND 企業CD =M_部門.企業CD), 
				(SELECT 取引銀行支店CD FROM M_企業 WHERE 企業CD = M_部門.企業CD),
				(SELECT 支店名 FROM M_銀行支店 , M_企業 WHERE 銀行CD = M_企業.取引銀行CD AND 銀行支店CD = M_企業.取引銀行支店CD AND 企業CD =M_部門.企業CD), 
				(CASE WHEN (SELECT 預金種別 FROM M_企業 WHERE 企業CD = M_部門.企業CD) = 0 THEN 1
					  WHEN (SELECT 預金種別 FROM M_企業 WHERE 企業CD = M_部門.企業CD) = 1 THEN 2
					  WHEN (SELECT 預金種別 FROM M_企業 WHERE 企業CD = M_部門.企業CD) = 9 THEN NULL ELSE NULL END),    
				(SELECT 口座番号 FROM M_企業 WHERE 企業CD = M_部門.企業CD), 
				(SELECT 口座名 FROM M_企業 WHERE 企業CD = M_部門.企業CD), 
				ﾕｰｻﾞID, 
				更新日付,
				ﾕｰｻﾞID, 
				更新日付
			FROM M_部門
			WHERE M_部門.企業CD = @numKaisou1Cd AND M_部門.店舗CD = @numKaisou2Cd AND M_部門.部門CD = @numKaisou3Cd
		END
	END
END
GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
