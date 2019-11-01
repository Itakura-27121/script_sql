SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_配送変更_仕入先営業所設定
GO


CREATE  TRIGGER TR_配送変更_仕入先営業所設定
ON 	M_仕入先営業所設定
FOR INSERT,UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_配送変更_仕入先営業所設定
■	版数		:	001
■	機能概要	:	M_仕入先営業所設定変更時にH_配送変更へ更新
■	備考		:
■	更新履歴	: 	2010/06/08 	新規作成 by 土井
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @Kigyo int
DECLARE @Siire int
DECLARE @varSysDate		varchar(19)		/* ｼｽﾃﾑ日付 */

	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')		/* SYSTEM日付取得 */
	SET @Kigyo = Null	
	SET @Siire = Null	

	/* INSERTEDテーブルからデータ取得 */
	SELECT @Kigyo = 企業CD, @Siire = 仕入先CD FROM INSERTED
	IF @Kigyo IS Not Null
		BEGIN
			DELETE FROM H_配送変更F
			WHERE 企業CD = @Kigyo AND 仕入先CD = @Siire
			INSERT INTO H_配送変更F(企業CD,仕入先CD) VALUES(@Kigyo, @Siire)
		END
	
	ELSE
		BEGIN
		/* DELETEDテーブルからデータ取得 */
		SELECT @Kigyo = 企業CD, @Siire = 仕入先CD FROM DELETED
		IF @Kigyo IS Not Null
			BEGIN
				DELETE FROM H_配送変更F
				WHERE 企業CD = @Kigyo AND 仕入先CD = @Siire
				INSERT INTO H_配送変更F(企業CD,仕入先CD)  VALUES(@Kigyo, @Siire)
			END
		END


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
