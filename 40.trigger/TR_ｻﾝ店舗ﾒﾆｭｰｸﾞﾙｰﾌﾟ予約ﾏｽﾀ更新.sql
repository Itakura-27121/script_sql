CREATE  TRIGGER TR_ｻﾝ店舗ﾒﾆｭｰｸﾞﾙｰﾌﾟ予約ﾏｽﾀ更新
ON 	dbo.M_ｻﾝ店舗ﾒﾆｭｰｸﾞﾙｰﾌﾟ予約
FOR INSERT,UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_ｻﾝ店舗ﾒﾆｭｰｸﾞﾙｰﾌ予約ﾟﾏｽﾀ更新
■	版数		:	001
■	機能概要	:	ｻﾝ店舗ﾒﾆｭｰｸﾞﾙｰﾌﾟ予約変更時処理
■	備考		:
■	更新履歴	: 	2002/08/26 	新規作成 by 宮城
■	更新履歴	: 	2002/09/23 	一括削除対応 by 宮城
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @Kigyo int
DECLARE @chkKigyo int
DECLARE @Tenpo int
DECLARE @varSysDate		varchar(19)		/* ｼｽﾃﾑ日付 */

	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')			/* SYSTEM日付取得 */

	SET @Kigyo = Null
	SELECT @Kigyo = 企業CD,@Tenpo = 店舗CD FROM DELETED
	IF @Kigyo IS Null
		SELECT @Kigyo= 企業CD,@Tenpo = 店舗CD  FROM INSERTED

	SET @chkKigyo=Null
	SELECT @chkKigyo=企業CD FROM  Z_配信ﾌｧｲﾙ作成 WHERE 企業CD =  @Kigyo AND 店舗CD = @Tenpo

	IF @chkKigyo IS Null and @Kigyo IS not Null
		INSERT INTO Z_配信ﾌｧｲﾙ作成 (企業CD,店舗CD,ﾕｰｻﾞID,更新日付) VALUES (@Kigyo,@Tenpo,'TRIGGER',@varSysDate)





