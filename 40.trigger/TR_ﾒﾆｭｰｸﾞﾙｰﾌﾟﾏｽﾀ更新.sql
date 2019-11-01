SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  TRIGGER TR_ﾒﾆｭｰｸﾞﾙｰﾌﾟﾏｽﾀ更新
GO

CREATE  TRIGGER TR_ﾒﾆｭｰｸﾞﾙｰﾌﾟﾏｽﾀ更新
ON 	M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ
FOR INSERT,UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_ﾒﾆｭｰｸﾞﾙｰﾌﾟﾏｽﾀ更新
■	版数		:	001
■	機能概要	:	ﾒﾆｭｰｸﾞﾙｰﾌﾟ変更時処理
■	備考		:
■	更新履歴	: 	2001/10/15 	新規作成 by 山村
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @Kigyo int
DECLARE @chkKigyo int
DECLARE @varSysDate		varchar(19)		/* ｼｽﾃﾑ日付 */

	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')			/* SYSTEM日付取得 */

	SET @Kigyo = Null
	SELECT @Kigyo = 企業CD FROM DELETED
	IF @Kigyo IS Null
		SELECT @Kigyo= 企業CD FROM INSERTED

	SET @chkKigyo=Null
	SELECT @chkKigyo=企業CD FROM  Z_配信ﾌｧｲﾙ作成 WHERE 企業CD =  @Kigyo AND 店舗CD = 0

	IF @chkKigyo IS Null
		INSERT INTO Z_配信ﾌｧｲﾙ作成 (企業CD,店舗CD,ﾕｰｻﾞID,更新日付) VALUES (@Kigyo,0,'TRIGGER',@varSysDate)
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
