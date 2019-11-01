SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  TRIGGER TR_社員ﾏｽﾀ更新
GO

CREATE  TRIGGER TR_社員ﾏｽﾀ更新
ON 	M_社員
FOR INSERT,UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_社員ﾏｽﾀ更新
■	版数		:	001
■	機能概要	:	社員変更時処理
■	備考		:
■	更新履歴	: 	2001/10/15 	新規作成 by 山村
■	更新履歴	: 	2002/10/15 	応援者は全店舗トリガが立つように修正 by 山村
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @Kigyo int
DECLARE @chkKigyo int
DECLARE @Tenpo int
DECLARE @NewTenpo int
DECLARE @ShinTenpo int
DECLARE @NewShinTenpo int
DECLARE @OuenFlg int
DECLARE @varSysDate		varchar(19)		/* ｼｽﾃﾑ日付 */

	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')			/* SYSTEM日付取得 */

	SET @Kigyo = Null
	SET @Tenpo = 0
	SET @ShinTenpo = 0
	SET @NewTenpo = 0
	SET @NewShinTenpo = 0
	SELECT @Kigyo = 企業CD,@Tenpo = 店舗CD,@ShinTenpo = 新店舗CD FROM DELETED
	SELECT @Kigyo = 企業CD,@NewTenpo = 店舗CD,@NewShinTenpo = 新店舗CD,@OuenFlg = 応援区分 FROM INSERTED

	IF @OuenFlg = 1
	BEGIN
		SET @chkKigyo=Null
		SELECT @chkKigyo=企業CD FROM  Z_配信ﾌｧｲﾙ作成 WHERE 企業CD =  @Kigyo AND 店舗CD = 0

		IF @chkKigyo IS Null
			INSERT INTO Z_配信ﾌｧｲﾙ作成 (企業CD,店舗CD,ﾕｰｻﾞID,更新日付) VALUES (@Kigyo,0,'TRIGGER',@varSysDate)
	END
		
	IF @Tenpo <> 0
	BEGIN
		SET @chkKigyo=Null
		SELECT @chkKigyo=企業CD FROM  Z_配信ﾌｧｲﾙ作成 WHERE 企業CD =  @Kigyo AND 店舗CD = @Tenpo

		IF @chkKigyo IS Null
			INSERT INTO Z_配信ﾌｧｲﾙ作成 (企業CD,店舗CD,ﾕｰｻﾞID,更新日付) VALUES (@Kigyo,@Tenpo,'TRIGGER',@varSysDate)
	END

	IF @ShinTenpo <> 0
	BEGIN
		SET @chkKigyo=Null
		SELECT @chkKigyo=企業CD FROM  Z_配信ﾌｧｲﾙ作成 WHERE 企業CD =  @Kigyo AND 店舗CD = @ShinTenpo

		IF @chkKigyo IS Null
			INSERT INTO Z_配信ﾌｧｲﾙ作成 (企業CD,店舗CD,ﾕｰｻﾞID,更新日付) VALUES (@Kigyo,@ShinTenpo,'TRIGGER',@varSysDate)
	END

	IF @NewTenpo <> 0
	BEGIN
		SET @chkKigyo=Null
		SELECT @chkKigyo=企業CD FROM  Z_配信ﾌｧｲﾙ作成 WHERE 企業CD =  @Kigyo AND 店舗CD = @NewTenpo

		IF @chkKigyo IS Null
			INSERT INTO Z_配信ﾌｧｲﾙ作成 (企業CD,店舗CD,ﾕｰｻﾞID,更新日付) VALUES (@Kigyo,@NewTenpo,'TRIGGER',@varSysDate)
	END

	IF @NewShinTenpo <> 0
	BEGIN
		SET @chkKigyo=Null
		SELECT @chkKigyo=企業CD FROM  Z_配信ﾌｧｲﾙ作成 WHERE 企業CD =  @Kigyo AND 店舗CD = @NewShinTenpo

		IF @chkKigyo IS Null
			INSERT INTO Z_配信ﾌｧｲﾙ作成 (企業CD,店舗CD,ﾕｰｻﾞID,更新日付) VALUES (@Kigyo,@NewShinTenpo,'TRIGGER',@varSysDate)
	END

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
