SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  TRIGGER TR_配送ﾋﾟｯｷﾝｸﾞ日_追加更新
GO


CREATE  TRIGGER TR_配送ﾋﾟｯｷﾝｸﾞ日_追加更新
ON 	M_配送ﾋﾟｯｷﾝｸﾞ日_追加
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_配送ﾋﾟｯｷﾝｸﾞ日_追加更新
■	版数		:	001
■	機能概要	:	配送部門配送ﾋﾟｯｷﾝｸﾞ日_追加変更時処理
■	備考		:
■	更新履歴	: 	2014/06/04 	新規作成 by 内田
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @HenkoDay		varchar(19)
DECLARE @Kigyo			int
DECLARE @HBumon			int
DECLARE @HPetern		int
DECLARE @Chiku		int
DECLARE @Tenpo		int
DECLARE @PickDay	int
DECLARE @varUser		varchar(8)
DECLARE @varUpDate		varchar(19)
DECLARE @varSysDate		varchar(19)		/* ｼｽﾃﾑ日付 */

	/* SYSTEM日付取得 */
	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

	/* 変数初期化 */
	SET @HenkoDay = ''
	SET @Kigyo = Null
	SET @HBumon = Null
	SET @HPetern = Null
	SET @Chiku = Null
	SET @Tenpo = Null
	SET @PickDay = Null
	SET @varUser=''
	SET @varUpDate=''

	/* DELETEDテーブルからデータ取得 */
	SELECT @HenkoDay = 更新日付, @Kigyo = 企業CD, @HBumon = 配送部門CD, @HPetern = 配送ﾊﾟﾀｰﾝCD, 
		@Chiku = 地区CD, @Tenpo = 店舗CD, @PickDay = ﾋﾟｯｷﾝｸﾞ日, 
		@varUser = ﾕｰｻﾞID, @varUpDate = 更新日付 
	FROM DELETED

	IF @Kigyo IS Not Null
		INSERT INTO M_履歴_配送ﾋﾟｯｷﾝｸﾞ日_追加
		(変更日付,企業CD,配送部門CD,配送ﾊﾟﾀｰﾝCD,地区CD,店舗CD,ﾋﾟｯｷﾝｸﾞ日,
		ﾕｰｻﾞID,更新日付)
		VALUES 
		(@varSysDate,@Kigyo,@HBumon,@HPetern,@Chiku,@Tenpo,@PickDay,
		@varUser,@varUpDate)

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
