SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  TRIGGER TR_発注締時間配送_追加更新
GO


CREATE  TRIGGER TR_発注締時間配送_追加更新
ON 	M_発注締時間配送_追加
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_発注締時間配送_追加更新
■	版数		:	001
■	機能概要	:	配送部門発注締時間_追加変更時処理
■	備考		:
■	更新履歴	: 	2014/06/04 	新規作成 by 内田
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @HenkoDay		varchar(19)
DECLARE @Kigyo			int
DECLARE @HBumon			int
DECLARE @Chiku		int
DECLARE @Tenpo		int
DECLARE @HYoubi		int
DECLARE @HacchuDay		varchar(10)
DECLARE @TNouhin		int
DECLARE @HPetern		int
DECLARE @HacchuTime		varchar(10)
DECLARE @varUser		varchar(8)
DECLARE @varUpDate		varchar(19)
DECLARE @varSysDate		varchar(19)		/* ｼｽﾃﾑ日付 */

	/* SYSTEM日付取得 */
	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

	/* 変数初期化 */
	SET @HenkoDay = ''
	SET @Kigyo = Null
	SET @HBumon = Null
	SET @Chiku = Null
	SET @Tenpo = Null
	SET @HYoubi = Null
	SET @HacchuDay = ''
	SET @TNouhin = Null
	SET @HPetern = Null
	SET @HacchuTime = ''
	SET @varUser=''
	SET @varUpDate=''

	/* DELETEDテーブルからデータ取得 */
	SELECT @HenkoDay = 更新日付, @Kigyo = 企業CD, @HBumon = 配送部門CD, 
		@Chiku = 地区CD, @Tenpo = 店舗CD, @HYoubi = 発注曜日, @HacchuDay = 発注日, 
		@TNouhin = 当日納品区分, @HPetern = 配送ﾊﾟﾀｰﾝCD, @HacchuTime = 発注締時間,
		@varUser = ﾕｰｻﾞＩＤ, @varUpDate = 更新日付 
	FROM DELETED

	IF @Kigyo IS Not Null
		INSERT INTO M_履歴_発注締時間配送_追加
		(変更日付,企業CD,配送部門CD,地区CD,店舗CD,発注曜日,発注日,
		当日納品区分,配送ﾊﾟﾀｰﾝCD,発注締時間,ﾕｰｻﾞID,更新日付)
		VALUES 
		(@varSysDate,@Kigyo,@HBumon,@Chiku,@Tenpo,@HYoubi,@HacchuDay,
		@TNouhin,@HPetern,@HacchuTime,@varUser,@varUpDate)

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
