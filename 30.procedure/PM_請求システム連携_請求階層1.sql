if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_請求システム連携_請求階層1]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_請求システム連携_請求階層1]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO


CREATE PROCEDURE PM_請求システム連携_請求階層1
	@numUserKbn  numeric(1,0)			/* 利用者区分 */
	,@numKaisou1Cd numeric(8,0)			/* 階層1CD */
	,@numInsertFlg  numeric(1,0)		/* 登録フラグ */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PM_請求システム連携_請求階層1
 *	機能概要	: 請求DB. M_請求階層1 に通常DBのマスタ設定を連携する
 *	引数		: numUserKbn		: 利用者区分
 *				: numKaisou1Cd		: 階層1CD 
 *				: numInsertFlg		: 0：INSERTしない、1：INSERTする 

 *	戻値		: 
 *	備考		: 
 *	更新履歴	: Rev 23.1.30  V2A9-458 請求システムID発行・紐付け機能の開発（s-1203） by メーダーヴィ
 ************************************************************************/
	DECLARE @numExistFlg numeric(1,0)          /* 存在チェックフラグ */
	SET @numExistFlg = CASE WHEN EXISTS(SELECT *
										FROM aspitdbext2012.aspit_seikyu.dbo.M_請求階層1 AS M_請求階層1
										WHERE M_請求階層1.階層1CD =  @numKaisou1Cd AND M_請求階層1.利用者区分 = @numUserKbn ) 
										THEN 1 
										ELSE 0 
										END
	
	IF 	@numUserKbn = 3
	BEGIN
		/*M_企業⇒M_請求階層1*/
		IF @numExistFlg = 1
		BEGIN
			UPDATE M_請求階層1
			SET 
				名称 = M_企業.企業名称, 
				略称 = M_企業.企業略称, 
				ｶﾅ名称 = M_企業.企業ｶﾅ名称, 
				担当者名 = M_企業.ASP担当窓口,
				郵便番号 = M_企業.所在地郵便番号, 
				住所1 = M_企業.所在地1, 
				住所2 = M_企業.所在地2,
				電話番号 = M_企業.電話番号, 
				FAX番号 = M_企業.FAX番号, 
				銀行CD = M_企業.取引銀行CD, 
				銀行名 = (SELECT 銀行名 FROM M_銀行 WHERE 銀行CD = M_企業.取引銀行CD), 
				銀行支店CD = M_企業.取引銀行支店CD,
				銀行支店名 =(SELECT 支店名 FROM M_銀行支店 WHERE 銀行CD = M_企業.取引銀行CD AND 銀行支店CD = M_企業.取引銀行支店CD), 
				口座種別 = M_企業.預金種別,  
				口座番号 = M_企業.口座番号, 
				口座名 = M_企業.口座名, 
				ﾒｰﾙｱﾄﾞﾚｽ1 = M_企業.ASP担当窓口ﾒｰﾙｱﾄﾞﾚｽ, 
				ﾒｰﾙｱﾄﾞﾚｽ2 = M_企業.ASP担当窓口副窓口ﾒｰﾙｱﾄﾞﾚｽ, 
				更新ﾕｰｻﾞID = M_企業.ﾕｰｻﾞID, 
				更新日時 = M_企業.更新日付
			FROM M_企業
			INNER JOIN
			M_請求階層1
			ON M_企業.企業CD = M_請求階層1.階層1CD
			WHERE M_請求階層1.階層1CD = @numKaisou1Cd AND M_請求階層1.利用者区分 = @numUserKbn
		END
		ELSE 
		BEGIN
			IF @numInsertFlg = 1
			BEGIN
				INSERT INTO M_請求階層1(
					利用者区分, 
					階層1CD, 
					企業参照階層, 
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
					登録ﾕｰｻﾞID, 
					登録日時,
					更新ﾕｰｻﾞID, 
					更新日時)
				SELECT
					3,
					企業CD,
					1, 
					企業名称, 
					企業略称, 
					企業ｶﾅ名称, 
					ASP担当窓口,
					1, 
					所在地郵便番号, 
					所在地1, 
					所在地2,
					電話番号, 
					FAX番号, 
					1, 
					取引銀行CD, 
					(SELECT 銀行名 FROM M_銀行 WHERE 銀行CD = M_企業.取引銀行CD), 
					取引銀行支店CD,
					(SELECT 支店名 FROM M_銀行支店 WHERE 銀行CD = M_企業.取引銀行CD AND 銀行支店CD = M_企業.取引銀行支店CD), 
					預金種別,  
					口座番号, 
					口座名, 
					ASP担当窓口ﾒｰﾙｱﾄﾞﾚｽ, 
					ASP担当窓口副窓口ﾒｰﾙｱﾄﾞﾚｽ, 
					ﾕｰｻﾞID, 
					更新日付,
					ﾕｰｻﾞID, 
					更新日付
				FROM M_企業
				WHERE M_企業.企業CD = @numKaisou1Cd
			END
		END
	END

	ELSE IF @numUserKbn = 2
	BEGIN
		/*M_仕入先⇒M_請求階層1*/
		IF @numExistFlg = 1
		BEGIN
			UPDATE M_請求階層1
			SET 
				名称 = M_仕入先.仕入先名称, 
				略称 = M_仕入先.仕入先略称 , 
				ｶﾅ名称 = M_仕入先.仕入先ｶﾅ名称 , 
				担当者名 = M_仕入先.ASP担当窓口, 
				郵便番号 = M_仕入先.所在地郵便番号, 
				住所1 = M_仕入先.所在地1, 
				住所2 = M_仕入先.所在地2,
				電話番号 = M_仕入先.電話番号, 
				FAX番号 = M_仕入先.FAX番号, 
				銀行CD = M_仕入先.取引銀行CD, 
				銀行名 = (SELECT 銀行名 FROM M_銀行 WHERE 銀行CD = M_仕入先.取引銀行CD), 
				銀行支店CD = M_仕入先.取引銀行支店CD,
				銀行支店名 =(SELECT 支店名 FROM M_銀行支店 WHERE 銀行CD = M_仕入先.取引銀行CD AND 銀行支店CD = M_仕入先.取引銀行支店CD), 
				口座種別 = M_仕入先.預金種別,  
				口座番号 = M_仕入先.口座番号, 
				口座名 = M_仕入先.口座名, 
				ﾒｰﾙｱﾄﾞﾚｽ1 = M_仕入先.ASP担当窓口ﾒｰﾙｱﾄﾞﾚｽ, 
				ﾒｰﾙｱﾄﾞﾚｽ2 = M_仕入先.ASP担当窓口副窓口ﾒｰﾙｱﾄﾞﾚｽ, 
				更新ﾕｰｻﾞID = M_仕入先.ﾕｰｻﾞID, 
				更新日時 = M_仕入先.更新日付
			FROM M_仕入先
			INNER JOIN
			M_請求階層1
			ON M_仕入先.仕入先CD = M_請求階層1.階層1CD
			WHERE M_請求階層1.階層1CD = @numKaisou1Cd AND M_請求階層1.利用者区分 = @numUserKbn
		END
		ELSE 
		BEGIN
			IF @numInsertFlg = 1
			BEGIN
				INSERT INTO M_請求階層1(
					利用者区分, 
					階層1CD, 
					企業参照階層, 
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
					登録ﾕｰｻﾞID, 
					登録日時,
					更新ﾕｰｻﾞID, 
					更新日時)
				SELECT
					2,
					仕入先CD,
					1, 
					仕入先名称, 
					仕入先略称, 
					仕入先ｶﾅ名称, 
					ASP担当窓口,
					1, 
					所在地郵便番号, 
					所在地1, 
					所在地2,
					電話番号, 
					FAX番号, 
					1, 
					取引銀行CD, 
					(SELECT 銀行名 FROM M_銀行 WHERE 銀行CD = M_仕入先.取引銀行CD), 
					取引銀行支店CD,
					(SELECT 支店名 FROM M_銀行支店 WHERE 銀行CD = M_仕入先.取引銀行CD AND 銀行支店CD = M_仕入先.取引銀行支店CD), 
					預金種別,  
					口座番号, 
					口座名, 
					ASP担当窓口ﾒｰﾙｱﾄﾞﾚｽ, 
					ASP担当窓口副窓口ﾒｰﾙｱﾄﾞﾚｽ, 
					ﾕｰｻﾞID, 
					更新日付,
					ﾕｰｻﾞID, 
					更新日付
				FROM M_仕入先
				WHERE M_仕入先.仕入先CD = @numKaisou1Cd
			END
		END
	END

	ELSE IF @numUserKbn = 6
	BEGIN
		/*M_メーカー⇒M_請求階層1*/
		IF @numExistFlg = 1
		BEGIN
			UPDATE M_請求階層1
			SET 
				名称 = M_ﾒｰｶｰ.ﾒｰｶｰ名称, 
				略称 = M_ﾒｰｶｰ.ﾒｰｶｰ略称, 
				ｶﾅ名称 = M_ﾒｰｶｰ.ﾒｰｶｰｶﾅ名称, 
				担当者名 = M_ﾒｰｶｰ.ASP担当窓口,
				郵便番号 = M_ﾒｰｶｰ.所在地郵便番号, 
				住所1 = M_ﾒｰｶｰ.所在地1, 
				住所2 = M_ﾒｰｶｰ.所在地2,
				電話番号 = M_ﾒｰｶｰ.電話番号, 
				FAX番号 = M_ﾒｰｶｰ.FAX番号, 
				ﾒｰﾙｱﾄﾞﾚｽ1 = M_ﾒｰｶｰ.ASP担当窓口ﾒｰﾙｱﾄﾞﾚｽ, 
				ﾒｰﾙｱﾄﾞﾚｽ2 = M_ﾒｰｶｰ.ASP担当窓口副窓口ﾒｰﾙｱﾄﾞﾚｽ, 
				更新ﾕｰｻﾞID = M_ﾒｰｶｰ.ﾕｰｻﾞID, 
				更新日時 = M_ﾒｰｶｰ.更新日付
			FROM M_ﾒｰｶｰ
			INNER JOIN
			M_請求階層1
			ON M_ﾒｰｶｰ.ASPITﾒｰｶｰCD = M_請求階層1.階層1CD
			WHERE M_請求階層1.階層1CD = @numKaisou1Cd AND M_請求階層1.利用者区分 = @numUserKbn
		END
		ELSE 
		BEGIN
			IF @numInsertFlg = 1
			BEGIN
				INSERT INTO M_請求階層1(
					利用者区分, 
					階層1CD, 
					企業参照階層, 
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
					ﾒｰﾙｱﾄﾞﾚｽ1, 
					ﾒｰﾙｱﾄﾞﾚｽ2, 
					登録ﾕｰｻﾞID, 
					登録日時,
					更新ﾕｰｻﾞID, 
					更新日時)
				SELECT
					6,
					ASPITﾒｰｶｰCD,
					1, 
					ﾒｰｶｰ名称, 
					ﾒｰｶｰ略称, 
					ﾒｰｶｰｶﾅ名称, 
					ASP担当窓口,
					1, 
					所在地郵便番号, 
					所在地1, 
					所在地2,
					電話番号, 
					FAX番号, 
					1, 
					ASP担当窓口ﾒｰﾙｱﾄﾞﾚｽ, 
					ASP担当窓口副窓口ﾒｰﾙｱﾄﾞﾚｽ, 
					ﾕｰｻﾞID, 
					更新日付,
					ﾕｰｻﾞID, 
					更新日付
				FROM M_ﾒｰｶｰ
				WHERE M_ﾒｰｶｰ.ASPITﾒｰｶｰCD = @numKaisou1Cd
			END
		END
	END
	
	--エラー発生時エラー通知メールを送信（再処理が必要）
	IF @@ERROR <> 0
	BEGIN
		--トランザクション
		BEGIN TRANSACTION
		
		INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
		VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', 0,  '～請求システムマスタ連携_異常終了～', 0)
		IF @@ERROR <> 0 GOTO Error_Rollback

		INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
		VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', 1,  '[PM_請求システム連携_請求階層1]の再実行が必要です', 0)
		IF @@ERROR <> 0 GOTO Error_Rollback

		INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
		VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', 99999,'引数：'+CONCAT('@numUserKbn = ',@numUserKbn)+CONCAT(', @numKaisou1Cd = ',@numKaisou1Cd)+CONCAT(', @numInsertFlg = ',@numInsertFlg), 0)
		IF @@ERROR <> 0 GOTO Error_Rollback
		
		--コミット
		COMMIT TRANSACTION
	END

	RETURN 0

Error_Rollback:
	--ロールバック
	BEGIN
		ROLLBACK TRANSACTION
    	RETURN 99
	END
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
