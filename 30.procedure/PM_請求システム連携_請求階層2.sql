if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_請求システム連携_請求階層2]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_請求システム連携_請求階層2]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO


CREATE PROCEDURE PM_請求システム連携_請求階層2
	@numUserKbn  numeric(1,0)			/* 利用者区分 */
	,@numKaisou1Cd numeric(8,0)			/* 階層1CD */
	,@numKaisou2Cd numeric(8,0)			/* 階層2CD */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PM_請求システム連携_請求階層2
 *	機能概要	: 請求DB. M_請求階層2 に通常DBのマスタ設定を連携する
 *	引数		: numUserKbn		: 利用者区分
 *				: numKaisou1Cd		: 階層1CD 
 *				: numKaisou2Cd		: 階層2CD 
 *	戻値		: 
 *	備考		: 
 *	更新履歴	: Rev 23.1.30  V2A9-458 請求システムID発行・紐付け機能の開発（s-1203） by メーダーヴィ
 *          	: Rev 23.12.14 V2A9-847 請求書システムへのマスタ連携仕様変更対応（s-1258） by 横尾
 ************************************************************************/
	IF NOT EXISTS (SELECT * FROM M_請求階層1 WHERE M_請求階層1.階層1CD = @numKaisou1Cd AND M_請求階層1.利用者区分 =@numUserKbn)
		RETURN 0

	DECLARE @numExistFlg numeric(1,0)          /* 存在チェックフラグ */
	SET @numExistFlg = CASE WHEN EXISTS(SELECT *
										FROM M_請求階層2
										WHERE M_請求階層2.階層1CD = @numKaisou1Cd AND M_請求階層2.階層2CD = @numKaisou2Cd AND M_請求階層2.利用者区分 = @numUserKbn) 
										THEN 1 
										ELSE 0 
										END

	IF @numUserKbn = 3
	BEGIN
		/*M_店舗⇒M_請求階層2*/
		IF @numExistFlg = 0
		BEGIN
			INSERT INTO M_請求階層2(
				利用者区分, 
				階層1CD,
				階層2CD, 
				企業情報参照階層, 
				名称, 
				略称, 
				ｶﾅ名称, 
				住所情報参照階層, 
				郵便番号, 
				住所1, 
				住所2,
				電話番号, 
				FAX番号, 
				銀行情報参照階層, 
				銀行CD, 
				銀行名, 
				銀行支店CD,
				銀行支店名, 
				口座種別,  
				口座番号, 
				口座名, 
				ﾒｰﾙｱﾄﾞﾚｽ1, 
				ﾒｰﾙｱﾄﾞﾚｽ2, 
				ﾒｰﾙｱﾄﾞﾚｽ3,
				ﾒｰﾙｱﾄﾞﾚｽ4,
				ﾒｰﾙｱﾄﾞﾚｽ5, 
				登録ﾕｰｻﾞID, 
				登録日時,
				更新ﾕｰｻﾞID, 
				更新日時)
			SELECT
				3,
				M_店舗.企業CD,
				M_店舗.店舗CD,
				2, 
				M_店舗.店舗名称,
				LEFT(M_店舗.店舗名称, 30), 
				M_店舗.店舗ｶﾅ名称, 
				2,
				M_店舗.所在地郵便番号, 
				M_店舗.所在地1, 
				M_店舗.所在地2,
				M_店舗.電話番号, 
				M_店舗.FAX番号, 
				2, 
				(SELECT 取引銀行CD FROM M_企業 WHERE 企業CD = M_店舗.企業CD), 
				(SELECT 銀行名 FROM M_銀行, M_企業 WHERE 銀行CD = M_企業.取引銀行CD AND 企業CD = M_店舗.企業CD), 
				(SELECT 取引銀行支店CD FROM M_企業 WHERE 企業CD = M_店舗.企業CD),
				(SELECT 支店名 FROM M_銀行支店, M_企業 WHERE 銀行CD = M_企業.取引銀行CD AND 銀行支店CD = M_企業.取引銀行支店CD AND 企業CD = M_店舗.企業CD), 
				(CASE (SELECT 預金種別 FROM M_企業 WHERE 企業CD = M_店舗.企業CD)
						WHEN  0 THEN 1
						WHEN  1 THEN 2
						ELSE NULL END),  
				(SELECT 口座番号 FROM M_企業 WHERE 企業CD = M_店舗.企業CD), 
				(SELECT 口座名 FROM M_企業 WHERE 企業CD = M_店舗.企業CD), 
				M_請求階層1.ﾒｰﾙｱﾄﾞﾚｽ1, 
				M_請求階層1.ﾒｰﾙｱﾄﾞﾚｽ2, 
				M_請求階層1.ﾒｰﾙｱﾄﾞﾚｽ3,
				M_請求階層1.ﾒｰﾙｱﾄﾞﾚｽ4,
				M_請求階層1.ﾒｰﾙｱﾄﾞﾚｽ5,
				M_店舗.ﾕｰｻﾞID, 
				M_店舗.更新日付,
				M_店舗.ﾕｰｻﾞID, 
				M_店舗.更新日付
			FROM M_店舗
			INNER JOIN
			M_請求階層1
			ON M_請求階層1.階層1CD = M_店舗.企業CD 
			WHERE M_店舗.企業CD = @numKaisou1Cd AND M_店舗.店舗CD = @numKaisou2Cd
		END
	END
	ELSE IF @numUserKbn = 2
	BEGIN
		/*M_仕入先営業所⇒M_請求階層2*/
		IF @numExistFlg = 0
		BEGIN
			INSERT INTO M_請求階層2(
				利用者区分, 
				階層1CD,
				階層2CD, 
				企業情報参照階層, 
				名称, 
				略称, 
				ｶﾅ名称, 
				担当者名,
				住所情報参照階層, 
				郵便番号, 
				住所1, 
				住所2,
				電話番号, 
				FAX番号, 
				銀行情報参照階層, 
				銀行CD, 
				銀行名, 
				銀行支店CD,
				銀行支店名, 
				口座種別,  
				口座番号, 
				口座名, 
				ﾒｰﾙｱﾄﾞﾚｽ1, 
				ﾒｰﾙｱﾄﾞﾚｽ2, 
				ﾒｰﾙｱﾄﾞﾚｽ3,
				ﾒｰﾙｱﾄﾞﾚｽ4,
				ﾒｰﾙｱﾄﾞﾚｽ5, 
				登録ﾕｰｻﾞID, 
				登録日時,
				更新ﾕｰｻﾞID, 
				更新日時)
			SELECT
				2,
				M_仕入先営業所.仕入先CD,
				M_仕入先営業所.営業所CD,
				2, 
				M_仕入先営業所.営業所名称,
				M_仕入先営業所.営業所略称, 
				M_仕入先営業所.営業所ｶﾅ名称, 
				M_仕入先営業所.ASP担当窓口,
				2,
				M_仕入先営業所.所在地郵便番号, 
				M_仕入先営業所.所在地1, 
				M_仕入先営業所.所在地2,
				M_仕入先営業所.電話番号, 
				M_仕入先営業所.FAX番号, 
				2, 
				(SELECT 取引銀行CD FROM M_仕入先 WHERE 仕入先CD = M_仕入先営業所.仕入先CD), 
				(SELECT 銀行名 FROM M_銀行, M_仕入先 WHERE 銀行CD = M_仕入先.取引銀行CD AND 仕入先CD = M_仕入先営業所.仕入先CD), 
				(SELECT 取引銀行支店CD FROM M_仕入先 WHERE 仕入先CD = M_仕入先営業所.仕入先CD),
				(SELECT 支店名 FROM M_銀行支店, M_仕入先 WHERE 銀行CD = M_仕入先.取引銀行CD AND 銀行支店CD = M_仕入先.取引銀行支店CD AND 仕入先CD = M_仕入先営業所.仕入先CD), 
				(CASE (SELECT 預金種別 FROM M_仕入先 WHERE 仕入先CD = M_仕入先営業所.仕入先CD)
					    WHEN 0 THEN 1
						WHEN 1 THEN 2
						ELSE NULL END),    
				(SELECT 口座番号 FROM M_仕入先 WHERE 仕入先CD = M_仕入先営業所.仕入先CD), 
				(SELECT 口座名 FROM M_仕入先 WHERE 仕入先CD = M_仕入先営業所.仕入先CD), 
				M_請求階層1.ﾒｰﾙｱﾄﾞﾚｽ1, 
				M_請求階層1.ﾒｰﾙｱﾄﾞﾚｽ2, 
				M_請求階層1.ﾒｰﾙｱﾄﾞﾚｽ3,
				M_請求階層1.ﾒｰﾙｱﾄﾞﾚｽ4,
				M_請求階層1.ﾒｰﾙｱﾄﾞﾚｽ5,
				M_仕入先営業所.ﾕｰｻﾞID, 
				M_仕入先営業所.更新日付,
				M_仕入先営業所.ﾕｰｻﾞID, 
				M_仕入先営業所.更新日付
			FROM M_仕入先営業所
			INNER JOIN
			M_請求階層1
			ON M_請求階層1.階層1CD = M_仕入先営業所.仕入先CD 
			WHERE M_仕入先営業所.仕入先CD = @numKaisou1Cd AND M_仕入先営業所.営業所CD = @numKaisou2Cd
		END
	END
END
GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO