SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  TRIGGER TR_配送ﾊﾟﾀｰﾝ設定更新
GO


CREATE  TRIGGER TR_配送ﾊﾟﾀｰﾝ設定更新
ON 	M_配送ﾊﾟﾀｰﾝ設定
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_配送ﾊﾟﾀｰﾝ設定更新
■	版数		:	001
■	機能概要	:	配送部門配送ﾊﾟﾀｰﾝ変更時処理
■	備考		:
■	更新履歴	: 	2005/12/19 	新規作成 by toho大森
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @HenkoDay		varchar(19)
DECLARE @Kigyo			int
DECLARE @HBumon			int
DECLARE @HPetern		int
DECLARE @Chiku		int
DECLARE @Tenpo		int
DECLARE @TNouhin		int
DECLARE @NouhinDay1	int
DECLARE @NouhinDay2	int
DECLARE @NouhinDay3	int
DECLARE @NouhinDay4	int
DECLARE @NouhinDay5	int
DECLARE @NouhinDay6	int
DECLARE @NouhinDay7	int
DECLARE @RHenkoDay		varchar(19)
DECLARE @RKigyo		int
DECLARE @RHBumon	int
DECLARE @RHPetern	int
DECLARE @RChiku		int
DECLARE @RTenpo		int
DECLARE @RTNouhin	int
DECLARE @RNouhinDay1	int
DECLARE @RNouhinDay2	int
DECLARE @RNouhinDay3	int
DECLARE @RNouhinDay4	int
DECLARE @RNouhinDay5	int
DECLARE @RNouhinDay6	int
DECLARE @RNouhinDay7	int
DECLARE @chkKigyo		int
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
	SET @TNouhin = Null
	SET @NouhinDay1 = Null
	SET @NouhinDay2 = Null
	SET @NouhinDay3 = Null
	SET @NouhinDay4 = Null
	SET @NouhinDay5 = Null
	SET @NouhinDay6 = Null
	SET @NouhinDay7 = Null
	SET @RHenkoDay = ''
	SET @RKigyo = Null
	SET @RHBumon = Null
	SET @RHPetern = Null
	SET @RChiku = Null
	SET @RTenpo = Null
	SET @RTNouhin = Null
	SET @RNouhinDay1 = Null
	SET @RNouhinDay2 = Null
	SET @RNouhinDay3 = Null
	SET @RNouhinDay4 = Null
	SET @RNouhinDay5 = Null
	SET @RNouhinDay6 = Null
	SET @RNouhinDay7 = Null
	SET @chkKigyo=Null
	SET @varUser=''
	SET @varUpDate=''

	/* DELETEDテーブルからデータ取得 */
	SELECT @HenkoDay = 更新日付, @Kigyo = 企業CD, @HBumon = 配送部門CD, @HPetern = 配送ﾊﾟﾀｰﾝCD, 
		@Chiku = 地区CD, @Tenpo = 店舗CD, @TNouhin = 当日納品区分,
		@NouhinDay1 = 納品日1, @NouhinDay2 = 納品日2, @NouhinDay3 = 納品日3, @NouhinDay4 = 納品日4, 
		@NouhinDay5 = 納品日5, @NouhinDay6 = 納品日6, @NouhinDay7 = 納品日7, 
		@varUser = ﾕｰｻﾞID, @varUpDate = 更新日付 
	FROM DELETED

--	IF @Kigyo IS Null
		/* INSERTEDテーブルからデータ取得 */
--		SELECT @HenkoDay = 更新日付, @Kigyo = 企業CD, @HBumon = 配送部門CD, @HPetern = 配送ﾊﾟﾀｰﾝCD, 
--			@Chiku = 地区CD, @Tenpo = 店舗CD, @TNouhin = 当日納品区分,
--			@NouhinDay1 = 納品日1, @NouhinDay2 = 納品日2, @NouhinDay3 = 納品日3, @NouhinDay4 = 納品日4, 
--			@NouhinDay5 = 納品日5, @NouhinDay6 = 納品日6, @NouhinDay7 = 納品日7 
--		FROM INSERTED

	/* 履歴テーブルからデータ取得 */
--	SELECT @RHenkoDay = 変更日付, @RKigyo = 企業CD, @RHBumon = 配送部門CD, @RHPetern = 配送ﾊﾟﾀｰﾝCD, 
--		@RChiku = 地区CD, @RTenpo = 店舗CD, @RTNouhin = 当日納品区分,
--		@RNouhinDay1 = 納品日1, @RNouhinDay2 = 納品日2, @RNouhinDay3 = 納品日3, @RNouhinDay4 = 納品日4, 
--		@RNouhinDay5 = 納品日5, @RNouhinDay6 = 納品日6, @RNouhinDay7 = 納品日7 
--	FROM M_履歴_配送ﾊﾟﾀｰﾝ設定
--	WHERE 企業CD = @Kigyo AND 配送部門CD = @HBumon AND 配送ﾊﾟﾀｰﾝCD = @HPetern
--	AND 地区CD = @Chiku AND 店舗CD = @Tenpo AND 当日納品区分 = @TNouhin
--	AND 変更日付 IN (
--		SELECT MAX(変更日付) FROM M_履歴_配送ﾊﾟﾀｰﾝ設定
--		WHERE 企業CD = @Kigyo AND 配送部門CD = @HBumon AND 配送ﾊﾟﾀｰﾝCD = @HPetern
--		AND 地区CD = @Chiku AND 店舗CD = @Tenpo AND 当日納品区分 = @TNouhin)

	/* 履歴テーブルに重複データがないかチェック */
--	SELECT @chkKigyo=企業CD FROM M_履歴_配送ﾊﾟﾀｰﾝ設定
--	WHERE 変更日付 = @HenkoDay AND 企業CD = @Kigyo AND 配送部門CD = @HBumon AND 配送ﾊﾟﾀｰﾝCD = @HPetern
--	AND 地区CD = @Chiku AND 店舗CD = @Tenpo AND 当日納品区分 = @TNouhin

--	IF @RKigyo IS Null
--		INSERT INTO M_履歴_配送ﾊﾟﾀｰﾝ設定
--		(変更日付,企業CD,配送部門CD,配送ﾊﾟﾀｰﾝCD,地区CD,店舗CD,当日納品区分,
--		納品日1,納品日2,納品日3,納品日4,納品日5,納品日6,納品日7,
--		ﾕｰｻﾞID,更新日付)
--		VALUES 
--		(@varSysDate,@Kigyo,@HBumon,@HPetern,@Chiku,@Tenpo,@TNouhin,
--		@NouhinDay1,@NouhinDay2,@NouhinDay3,@NouhinDay4,
--		@NouhinDay5,@NouhinDay6,@NouhinDay7,
--		'TRIGGER',@varSysDate)
--	ELSE

	/* DELETEDテーブル内容と履歴テーブル最新内容が一致せず、履歴に重複データがない場合INSERT */
--	IF (@Kigyo <> @RKigyo OR @HBumon <> @RHBumon OR @HPetern <> @RHPetern OR 
--		@Chiku <> @RChiku OR @Tenpo <> @RTenpo OR @TNouhin <> @RTNouhin OR 
--		@NouhinDay1 <> @RNouhinDay1 OR @NouhinDay2 <> @RNouhinDay2 OR @NouhinDay3 <> @RNouhinDay3 OR 
--		@NouhinDay4 <> @RNouhinDay4 OR @NouhinDay5 <> @RNouhinDay5 OR @NouhinDay6 <> @RNouhinDay6 OR 
--		@NouhinDay7 <> @RNouhinDay7) /*AND @chkKigyo IS Null*/

	IF @Kigyo IS Not Null
		INSERT INTO M_履歴_配送ﾊﾟﾀｰﾝ設定
		(変更日付,企業CD,配送部門CD,配送ﾊﾟﾀｰﾝCD,地区CD,店舗CD,当日納品区分,
		納品日1,納品日2,納品日3,納品日4,納品日5,納品日6,納品日7,
		ﾕｰｻﾞID,更新日付)
		VALUES 
		(@varSysDate,@Kigyo,@HBumon,@HPetern,@Chiku,@Tenpo,@TNouhin,
		@NouhinDay1,@NouhinDay2,@NouhinDay3,@NouhinDay4,
		@NouhinDay5,@NouhinDay6,@NouhinDay7,
		@varUser,@varUpDate)

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
