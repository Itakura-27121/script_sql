SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_配送変更_配送基本地区
GO


CREATE  TRIGGER TR_配送変更_配送基本地区
ON 	M_配送基本地区
FOR INSERT,UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_配送変更_配送基本地区
■	版数		:	001
■	機能概要	:	M_配送基本地区変更時にH_配送変更へ更新
■	備考		:
■	更新履歴	: 	2010/06/08 	新規作成 by 土井
■	更新履歴	: 	2010/11/05 	複数行DELETEが発生した場合の不具合対応 by M.Iiduka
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
			INSERT INTO H_配送変更F(企業CD,仕入先CD)	
			SELECT 企業CD,仕入先CD 
			FROM INSERTED
		END
	
	ELSE
		BEGIN
		/* DELETEDテーブルからデータ取得 */
		SELECT @Kigyo = 企業CD, @Siire = 仕入先CD FROM DELETED
		IF @Kigyo IS Not Null
			BEGIN
				DELETE FROM H_配送変更F
				WHERE 企業CD = @Kigyo AND 仕入先CD = @Siire
				INSERT INTO H_配送変更F(企業CD,仕入先CD)	
				SELECT 企業CD,仕入先CD 
				FROM DELETED GROUP BY 企業CD,仕入先CD
			END
		END


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
