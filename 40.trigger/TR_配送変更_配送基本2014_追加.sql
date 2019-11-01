USE [aspit]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO




CREATE  TRIGGER [dbo].[TR_配送変更_配送基本2014_追加]
ON 	[dbo].[M_配送基本2014_追加]
FOR INSERT,UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_配送変更_配送基本2014_追加
■	版数		:	001
■	機能概要	:	M_配送基本2014_追加変更時にH_配送変更へ更新
■	備考		:
■	更新履歴	: 	2014/05/19 	新規作成 by 内田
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
			INSERT INTO H_配送変更F(企業CD,仕入先CD)  VALUES(@Kigyo, @Siire)	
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

