SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP PROCEDURE PS_仕入伝票更新
GO

CREATE  PROCEDURE PS_仕入伝票更新
	 @KigyoCd int					/* 企業CD */
	,@KigyoDenpyoNo int				/* 企業伝票番号 */
	,@DenpyoDataH varchar(85)		/* 元企業伝票番号(8),店舗CD(4),部門CD(4),仕入先CD(8),科目CD(8)
									   仕入日(10),精算仕入日(10),伝票区分(1),支払区分(1),営業所CD(3),
									   発注日(10),仕入先伝票番号(8),検品区分(1),摘要設定(1),設定消費税(2,0), 現消費税(2,0), 配送ﾊﾟﾀｰﾝCD(4,0)*/
	,@DenpyoKingakuH varchar(55)	/* 追加ﾌﾗｸﾞ(1),合計金額(8,1),外税対象金額(8,1),外税消費税金額(8,1),店舗合計金額(8,1),店舗外税対象金額(8,1),店舗外税消費税金額(8,1)*/
	,@DenpyoBikoKbn varchar(1)		/* 備考表示区分 */
    ,@DenpyoBikoH varchar(100)      /* 企業側備考(100) */
	,@DenpyoDataM varchar(618)		/* 企業食材CD(13),業者食材CD(13),発注数量(10,1),出荷数量(10,1),単価(9),店舗単価(9),摘要CD(4)*/
	,@DenpyoKingakuM varchar(288)	/* 追加ﾌﾗｸﾞ(1),行番号(2),仕入数量(10,1),金額(8,1),店舗金額(8,1) */
	,@DenpyoTekiyoM varchar(360)    /* 摘要文言(60)*/
	,@UserID varchar(8)				/* ﾕｰｻﾞID */
	,@LastUpd varchar(19)			/* 最終更新日付*/

AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PS_仕入伝票更新
//  版数		: 001
//  機能概要	: S_仕入伝票(HF,MF)の追加・更新
//  引数		: 
//  戻り値		:
//  備考		:
//  更新履歴　	: 2001/02/06 Ver 001 by 山村
//				: 2001/03/22 Ver 002 by 山村　金額・数量のマイナス対応
//				: 2001/03/29 Ver 003 by 山村　発注日・検品区分・仕入先伝票番号追加
//				: 2001/05/15 Ver 004 by 山村  食材CDのタイプ変更による修正
//				: 2001/11/06 Rev 1.1.0 by 山村 発注日無対応
//				: 2002/02/28 Rev 2.1.0 by 山村 在庫処理対応
//				: 2002/04/11 Rev 2.2.0 by 中本 在庫処理対応
//				: 2002/04/11 Rev 2.2.1 by 山村 在庫締未入力時対応
//				: 2002/07/03 Rev 2.2.2 by 中本 在庫締未入力時対応
//				: 2002/08/23 Rev 2.3.2 by 山村 返品処理対応(企業側より作成した伝票)
//				: 2002/10/10 Rev 2.3.3 by 山村 バグ修正
//				: 2003/05/08 Rev 3.5.8 by 山村 買掛締チェックバグ修正(締日と同日がチェックで引っかからない)
//				: 2004/02/17 Rev 4.2.17 by 山村 買掛締チェックをVK_買掛制御日をみるように変更
//				: 2005/06/06 Rev 5.6.6 by 山村 科目指定（変更）対応
//				: 2006/10/26 Rev 6.10.26 by 山村 数量0も登録するように変更 対応
//				: 2007/05/29 Rev 7.5.29 by 山村 翌月棚卸出庫数の計算のバグ修正 (+ → -)
//              : 2007/07/11 Rev 7.7.11 by 大庭 「摘要」「備考」追加対応
//              : 2011/03/07 Rev 11.3.7 by 鈴木 在庫ｺﾝﾄﾛｰﾙ存在時に未来月度の入力が出来ないバグを修正
//              : 2013/05/27 Rev13.5.27 by 酒匂 経費科目在庫計上区分および単価計算区分2対応 G_在庫FINSERT時のバグ修正 
//        　	: 2013/09/22 Rev13.9.22 INS時当月の最終仕入がセットされないバグ修正 G_在庫FINSERT時のバグ修正 by yamamura
//              : 2014/02/20 Rev14.2.20 by 安田 消費税率対応 
//              : 2014/02/20 Rev14.5.12 by 安田 配送ﾊﾟﾀｰﾝ対応
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*		定義		*/
/*------------------*/

/* 共通変数 */
DECLARE @intLoopCnt		int 			/* ﾙｰﾌﾟｶｳﾝﾀ */
DECLARE @intTuikaKbn	int				/* 追加ﾌﾗｸﾞ (0:更新 1:追加 9:ﾃﾞｰﾀなし) */
DECLARE @varSysDate		varchar(19)		/* ｼｽﾃﾑ日付 */
DECLARE @intError		int				/* ｴﾗｰｺｰﾄﾞ */
DECLARE @numChkCd		numeric(8,0)	/* ﾏｽﾀ存在ﾁｪｯｸ用CD */
DECLARE @strKaikake		varchar(10)	/* 買掛締用 */
DECLARE @R_value		int				/* 戻り値 */

/* S_仕入伝票HF用変数 */
DECLARE @numMotoKigyoDenpyoNo	numeric(8,0)	/* 元企業伝票番号 */
DECLARE @numTenpoCd				numeric(4,0)	/* 店舗CD */
DECLARE @numShiireCd			numeric(8,0)	/* 仕入先CD */
DECLARE @numBumonCd				numeric(4,0)	/* 部門CD */
DECLARE @numKamokuCd			numeric(8,0)	/* 科目CD */
DECLARE @varShiireDate			varchar(10)		/* 仕入日 */
DECLARE @varSeisanDate			varchar(10)		/* 精算仕入日 */
DECLARE @intDenpyoKbn			int				/* 伝票区分 */
DECLARE @intShiharaiKbn			int				/* 支払区分 */
DECLARE @numTotalKingaku		numeric(8,0)	/* 合計金額 */
DECLARE @numSotozeiTaisyo		numeric(8,0)	/* 外税対象金額 */
DECLARE @numSyohizei			numeric(8,0)	/* 外税消費税金額 */
DECLARE @numTenpoTotalKingaku	numeric(8,0)	/* 店舗合計金額 */
DECLARE @numTenpoSotozeiTaisyo	numeric(8,0)	/* 店舗外税対象金額 */
DECLARE @numTenpoSyohizei		numeric(8,0)	/* 店舗外税消費税金額 */
DECLARE @numEigyoCd				numeric(3,0)	/* 営業所CD */
DECLARE @varHattyuDate			varchar(10)		/* 発注日 */
DECLARE @numShiireDenpyoNo		numeric(8,0)	/* 仕入先伝票番号 */
DECLARE @intKenpinKbn			int				/* 検品区分 */
DECLARE @intTekiyoSettei        int             /* 摘要設定 */
DECLARE @inSyouhizeiRate        int             /* 設定消費税率 */
DECLARE @intSyouhizeiRateNow    int             /* 現消費税率 */
DECLARE @intHaisouPatternCD     int             /* 配送ﾊﾟﾀｰﾝCD */

/* S_仕入伝票MF用変数 */
DECLARE @intStartNo				int 			/* 開始位置 */
DECLARE @intStartNo2			int 			/* 開始位置 */
DECLARE @intStartNo3			int 			/* 開始位置 */
DECLARE @numRowNo				int				/* 行番号 */
/*DECLARE @numKigyoSyokuzaiCd	numeric(13,0)*/	/* 企業食材CD */
/*DECLARE @numGyotaiSyokuzaiCd	numeric(13,0)*/	/* 業者食材CD */
DECLARE @numKigyoSyokuzaiCd		varchar(13)		/* 企業食材CD */
DECLARE @numGyotaiSyokuzaiCd	varchar(13)		/* 業者食材CD */
DECLARE @numHattyuSu			money			/* 発注数量 */
DECLARE @numSyukkaSu			money			/* 出荷数量 */
DECLARE @numShiireSu			money			/* 仕入数量 */
DECLARE @numTanka				money			/* 単価 */
DECLARE @intKingaku				numeric(8,0)	/* 金額 */
DECLARE @numTenpoTanka			money			/* 店舗単価 */
DECLARE @intTenpoKingaku		numeric(8,0)	/* 店舗金額 */
DECLARE @intunCnt				int				/* 追加しない明細の数 */
DECLARE @intKessan				int 			/* 決算日 */
DECLARE @intGetudoFlg			int 			/* 月度ﾌﾗｸﾞ */
DECLARE @intTekiyoCd            int             /* 摘要CD */
DECLARE @varTekiyoMongon        varchar(60)     /* 摘要文言 */

DECLARE @vcrSyokuzaiCd	varchar(13)     /* 企業食材CD */
DECLARE @vcrKigyo		numeric(8,0)    /* 企業CD */
DECLARE @vcrTenpo		numeric(4,0)    /* 店舗CD */
DECLARE @vcrBumon		numeric(4,0)   	/* 部門CD */
DECLARE @vcrSu			money    		/* 数量 */
DECLARE @vcrTenpoKin	numeric(9,0)    /* 店舗金額 */
DECLARE @vcrTenpoTan	money    		/* 店舗金額 */
DECLARE @vcrHonbuKin	numeric(9,0)   	/* 本部金額 */
DECLARE @vcrHonbuTan	money   		/* 本部金額 */
DECLARE @vcrDate		varchar(10)    	/* 精算仕入日 */
DECLARE @vcrKbn			int		    	/* 伝票区分 */
DECLARE @vcrKeihiKeijoKbn	int		   	/* 経費科目在庫計上区分(0:計上しない、1:計上する)	Rev13.5.27 */
DECLARE @vcrKeihiKbn		int	    	/* 経費区分			   (0:仕入、	  1:経費)  		Rev13.5.27 */
DECLARE @vcrTankaKbnS		int	    	/* 単価計算区分2	   (0:部門単位、  1:店舗単位) 	Rev13.5.27 */
DECLARE @vcrDateShime	varchar(7)     	/* 在庫締日 */
DECLARE @vcrFromDateGetu	varchar(10) /* 月度開始日 */
DECLARE @vcrToDateGetu	varchar(10)     /* 月度終了日 */
DECLARE @vcrDateTana	varchar(10)    	/* 対象月度の最新棚卸日 */
DECLARE @chkKigyo       numeric(8,0)    /* Check用企業CD */

DECLARE @intZaikoFlg	int						/* 在庫ﾌﾗｸﾞ */
DECLARE @intWork_Z		int						/* 在庫ワーク変数 */
DECLARE @vcrDateTana_Saishin	varchar(10)    	/* 最新棚卸日 */
DECLARE @vcrGetsudo_From		varchar(10)     /* 月度範囲(From) */
DECLARE @vcrGetsudo_To 			varchar(10)     /* 月度範囲(TO) */
DECLARE @TsukiKbn 				int             /* 月区分 (0:当月,1:翌月) */
DECLARE @ShimeNengetsu 			varchar(7)		/* 締年月 */

DECLARE @intKoshinKbn	int				/*更新ﾌﾗｸﾞ*/

/*------------------*/
/*	 	処理		*/
/*------------------*/


/* S_仕入伝票HF用変数SET */
SET @numMotoKigyoDenpyoNo=CONVERT(numeric,SUBSTRING(@DenpyoDataH,1,8))			/* 元企業伝票番号 */
SET @numTenpoCd=CONVERT(numeric,SUBSTRING(@DenpyoDataH,9,4))					/* 店舗CD */
SET @numBumonCd=CONVERT(numeric,SUBSTRING(@DenpyoDataH,13,4))					/* 部門CD */
SET @numShiireCd=CONVERT(numeric,SUBSTRING(@DenpyoDataH,17,8))					/* 仕入先CD */
SET @numKamokuCd=CONVERT(numeric,SUBSTRING(@DenpyoDataH,25,8))					/* 科目CD */
SET @varShiireDate=SUBSTRING(@DenpyoDataH,33,10)								/* 仕入日 */
SET @varSeisanDate=SUBSTRING(@DenpyoDataH,43,10)								/* 精算仕入日 */
SET @intDenpyoKbn=CONVERT(int,SUBSTRING(@DenpyoDataH,53,1))						/* 伝票区分 */
SET @intShiharaiKbn=CONVERT(int,SUBSTRING(@DenpyoDataH,54,1))					/* 支払区分 */
SET @numEigyoCd=CONVERT(int,SUBSTRING(@DenpyoDataH,55,3))						/* 営業所CD */
SET @varHattyuDate=REPLACE(SUBSTRING(@DenpyoDataH,58,10),' ','')				/* 発注日 */
SET @numShiireDenpyoNo=CONVERT(numeric,SUBSTRING(@DenpyoDataH,68,8))			/* 仕入先伝票番号 */
SET @intKenpinKbn=CONVERT(int,SUBSTRING(@DenpyoDataH,76,1))						/* 検品区分 */
SET @intTuikaKbn=CONVERT(int,SUBSTRING(@DenpyoKingakuH,1,1))					/* 追加ﾌﾗｸﾞ */
SET @numTotalKingaku=CONVERT(numeric,SUBSTRING(@DenpyoKingakuH,2,9))			/* 合計金額 */
SET @numSotozeiTaisyo=CONVERT(numeric,SUBSTRING(@DenpyoKingakuH,11,9))			/* 外税対象金額 */
SET @numSyohizei=CONVERT(numeric,SUBSTRING(@DenpyoKingakuH,20,9))				/* 外税消費税金額 */
SET @numTenpoTotalKingaku=CONVERT(numeric,SUBSTRING(@DenpyoKingakuH,29,9))		/* 合計金額 */
SET @numTenpoSotozeiTaisyo=CONVERT(numeric,SUBSTRING(@DenpyoKingakuH,38,9))		/* 外税対象金額 */
SET @numTenpoSyohizei=CONVERT(numeric,SUBSTRING(@DenpyoKingakuH,47,9))			/* 外税消費税金額 */
SET @intTekiyoSettei=CONVERT(int,SUBSTRING(@DenpyoDataH,77,1))			        /* 摘要設定 */
SET @inSyouhizeiRate=CONVERT(int,SUBSTRING(@DenpyoDataH,78,2))			        /* 設定消費税率 */
SET @intSyouhizeiRateNow=CONVERT(int,SUBSTRING(@DenpyoDataH,80,2))			    /* 現消費税率 */
SET @intHaisouPatternCD=CONVERT(int,SUBSTRING(@DenpyoDataH,82,4))			    /* 配送ﾊﾟﾀｰﾝCD */

/* M_企業存在ﾁｪｯｸ */
SET @numChkCd = NULL
SELECT 
	@intKessan = 決算日,
	@intGetudoFlg = 月度ﾌﾗｸﾞ
FROM 
	M_企業 
WHERE 
	企業CD = @KigyoCd

IF @intKessan IS NULL 
	RETURN 100 

/* M_店舗存在ﾁｪｯｸ  */
SET @numChkCd = NULL
SELECT 
	@numChkCd = 店舗CD 
FROM 
	M_店舗 
WHERE 
	企業CD = @KigyoCd
AND 店舗CD = @numTenpoCd

IF @numChkCd IS NULL 
	RETURN 200

/* M_部門存在ﾁｪｯｸ */
IF @numBumonCd <> 0
BEGIN
	SET @numChkCd = NULL
	SELECT 
		@numChkCd = 部門CD 
	FROM 
		M_部門 
	WHERE 
		部門CD = @numBumonCd
	AND	企業CD = @KigyoCd
	AND 店舗CD = @numTenpoCd

	IF @numChkCd IS NULL 
		RETURN 300 
END

/* M_仕入先存在ﾁｪｯｸ */
SET @numChkCd = NULL
SELECT 
	@numChkCd = 仕入先CD 
FROM 
	M_仕入先 
WHERE 
	仕入先CD = @numShiireCd

IF @numChkCd IS NULL 
	RETURN 400

IF @numKamokuCd <> 0
BEGIN
	/* M_科目存在ﾁｪｯｸ */
	SET @numChkCd = NULL
	SELECT 
		@numChkCd = 科目CD 
	FROM 
		M_科目 
	WHERE 
		科目CD = @numKamokuCd
	AND	企業CD = @KigyoCd

	IF @numChkCd IS NULL 
		RETURN 500
END
	
/* S_買掛締Fﾁｪｯｸ */
SET @strKaikake = ''
SELECT 
	@strKaikake = 買掛締年月日 
FROM 
	VK_買掛制御日
WHERE 
	仕入先CD = @numShiireCd
AND	企業CD = @KigyoCd
AND   	買掛締年月日 >= @varSeisanDate

IF @strKaikake<>'' 
	RETURN '9' + REPLACE(@strKaikake,'/','')

/* M_在庫ｺﾝﾄﾛｰﾙが存在する企業のみ在庫処理を行う 2002/04/11 by nakamoto ---s */

/* M_在庫ｺﾝﾄﾛｰﾙが存在するか？ */
SET @intZaikoFlg = 0
SELECT 
	@intZaikoFlg = COUNT(企業CD)
	,@ShimeNengetsu = 締年月
	,@vcrKeihiKeijoKbn = 経費科目在庫計上区分	/* Rev13.5.27 add */
	,@vcrTankaKbnS = 単価計算区分2				/* Rev13.5.27 add */
FROM 
	M_在庫ｺﾝﾄﾛｰﾙ
WHERE 
	企業CD = @KigyoCd
GROUP BY 締年月, 経費科目在庫計上区分, 単価計算区分2

/* 在庫締Fﾁｪｯｸ */
IF @intZaikoFlg = 1
BEGIN
	/* ①指定精算仕入日が締処理済みか？ */
	SET @strKaikake = NULL
	SELECT 
		@strKaikake = 締年月
	FROM 
		M_在庫ｺﾝﾄﾛｰﾙ
	WHERE 企業CD = @KigyoCd
	AND   	締年月 >= dbo.fn_GetGetsudo(@varSeisanDate,@intKessan,@intGetudoFlg)
	
	/* 存在した場合、締処理済みｴﾗｰ */
	IF @strKaikake<>'' and Not @strKaikake IS NULL
	BEGIN 
		SELECT @vcrToDateGetu=終了日 FROM dbo.fn_GetGetsudoHanni(@strKaikake,@intKessan,@intGetudoFlg)
		RETURN '7' + REPLACE(@vcrToDateGetu,'/','')
	END
	
	/* ②指定精算仕入日が在庫管理期間内か？ */
	IF NOT @ShimeNengetsu IS NULL and @ShimeNengetsu<>''
	BEGIN
		SET @strKaikake = NULL
		SELECT 
			@strKaikake = LEFT(REPLACE(CONVERT(varchar,DATEADD(m,3,締年月 + '/01'),120),'-','/'),7)
		FROM 
			M_在庫ｺﾝﾄﾛｰﾙ
		WHERE 企業CD = @KigyoCd
		AND   	LEFT(REPLACE(CONVERT(varchar,DATEADD(m,2,締年月 + '/01'),120),'-','/'),7) < dbo.fn_GetGetsudo(@varSeisanDate,@intKessan,@intGetudoFlg)
		
		/* 存在した場合、在庫管理期間外ｴﾗｰ */
		IF @strKaikake<>'' and Not @strKaikake IS NULL
		BEGIN 
			SELECT @vcrFromDateGetu=開始日 FROM dbo.fn_GetGetsudoHanni(@strKaikake,@intKessan,@intGetudoFlg)
			RETURN '8' + REPLACE(@vcrFromDateGetu,'/','')
		END
	END
	ELSE
	BEGIN
		SET @varSysDate=LEFT(REPLACE(CONVERT(varchar,DATEADD(m,-1,GETDATE()),120),'-','/'),10)			
		IF dbo.fn_GetGetsudo(@varSysDate,@intKessan,@intGetudoFlg)>dbo.fn_GetGetsudo(@varSeisanDate,@intKessan,@intGetudoFlg)
		BEGIN 
			SET @varSysDate=LEFT(REPLACE(CONVERT(varchar,DATEADD(m,-2,GETDATE()),120),'-','/'),10)			
			SET @varSysDate = dbo.fn_GetGetsudo(@varSysDate,@intKessan,@intGetudoFlg)
			SELECT @vcrFromDateGetu=終了日 FROM dbo.fn_GetGetsudoHanni(@varSysDate,@intKessan,@intGetudoFlg)
			RETURN '6' + REPLACE(@vcrFromDateGetu,'/','')
		END
		
		SET @varSysDate=LEFT(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),10)			
		IF dbo.fn_GetGetsudo(@varSysDate,@intKessan,@intGetudoFlg)<dbo.fn_GetGetsudo(@varSeisanDate,@intKessan,@intGetudoFlg)
		BEGIN 
			SET @varSysDate=LEFT(REPLACE(CONVERT(varchar,DATEADD(m,1,GETDATE()),120),'-','/'),10)			
			SET @varSysDate = dbo.fn_GetGetsudo(@varSysDate,@intKessan,@intGetudoFlg)
			SELECT @vcrToDateGetu=開始日 FROM dbo.fn_GetGetsudoHanni(@varSysDate,@intKessan,@intGetudoFlg)
			RETURN '5' + REPLACE(@vcrToDateGetu,'/','')
		END
	END
END
/* M_在庫ｺﾝﾄﾛｰﾙが存在する企業のみ在庫処理を行う 2002/04/11 by nakamoto ---e */

/* SYSTEM日付取得 */
SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

BEGIN TRANSACTION	/* トランザクション */

/* M_在庫ｺﾝﾄﾛｰﾙが存在する企業のみ在庫処理を行う 2002/04/11 by nakamoto ---s */
IF @intZaikoFlg = 1
BEGIN
	/* 在庫処理追加 2002/02/28 by yamamura ---s */
		/* 在庫調整(削除) */
		DECLARE csrKoushinSyokuzai CURSOR FOR 
		SELECT S_仕入伝票HF.企業CD,S_仕入伝票HF.店舗CD,S_仕入伝票HF.部門CD,S_仕入伝票MF.企業食材CD,
			仕入数量,店舗仕入金額,仕入金額,S_仕入伝票HF.精算仕入日,S_仕入伝票HF.伝票区分
			,M_科目.経費区分	/* Rev13.5.27 add */
		FROM 	S_仕入伝票MF 
		INNER JOIN S_仕入伝票HF
			ON S_仕入伝票MF.企業CD = S_仕入伝票HF.企業CD AND S_仕入伝票MF.企業伝票番号 = S_仕入伝票HF.企業伝票番号
		LEFT JOIN M_科目 		/* Rev13.5.27 add */
			ON S_仕入伝票HF.企業CD=M_科目.企業CD 
			AND S_仕入伝票HF.科目CD=M_科目.科目CD 			
		WHERE S_仕入伝票HF.企業CD = @KigyoCd AND S_仕入伝票HF.企業伝票番号 IN (@KigyoDenpyoNo) 
		ORDER BY S_仕入伝票HF.企業CD,S_仕入伝票HF.店舗CD,S_仕入伝票HF.部門CD,S_仕入伝票HF.精算仕入日,S_仕入伝票MF.企業食材CD
	
		/* カーソルのオープン */
		OPEN csrKoushinSyokuzai	
	
		/* レコードデータの読込み */
		FETCH NEXT FROM csrKoushinSyokuzai 
		      INTO @vcrKigyo,
				   @vcrTenpo,
				   @vcrBumon,
				   @vcrSyokuzaiCd,
				   @vcrSu,
				   @vcrTenpoKin,
				   @vcrHonbuKin,
				   @vcrDate,
				   @vcrKbn,
				   @vcrKeihiKbn	/* Rev13.5.27 add */
	
		/* 対象食材がある場合のみ処理 */
		IF @@FETCH_STATUS <> -1 
		BEGIN
			/* 取得件数分繰り返す */
			WHILE @@FETCH_STATUS <> -1
			BEGIN

				/* 返品 */
				IF @vcrKbn = 1
					BEGIN
						SET @vcrSu = -1 * @vcrSu
						SET @vcrTenpoKin = -1 * @vcrTenpoKin
						SET @vcrHonbuKin = -1 * @vcrHonbuKin
					END

			   	/* Rev13.5.27 add-start */
				/* 経費区分在庫計上区分=0（計上しない）の場合、経費科目は数量・金額を更新しない */
				IF @vcrKeihiKeijoKbn = 0 and @vcrKeihiKbn = 1
					BEGIN
						SET @vcrSu = 0
						SET @vcrTenpoKin = 0
						SET @vcrHonbuKin = 0
					END
			   	/* Rev13.5.27 add-end */

				/* 在庫ﾌｧｲﾙ存在ﾁｪｯｸ */
				SET @intWork_Z = 0
				SET @vcrDateShime = 0
				SELECT
				    @intWork_Z = COUNT(*)
				   ,@vcrDateShime = MAX(年月)
				FROM
				    G_在庫F
				WHERE
				    企業CD = @vcrKigyo
				    AND 店舗CD = @vcrTenpo
				    AND 部門CD = @vcrBumon
				    AND 企業食材CD = @vcrSyokuzaiCd
			
				IF @ShimeNengetsu IS NULL OR @ShimeNengetsu = ''
				BEGIN	/* 在庫締年月が存在しない場合 */
				    IF @intWork_Z = 0
						/* 在庫ファイルが存在しない場合はシステム日付-1ヶ月を使用する */
					    SET @vcrDateShime = CONVERT(varchar(7),dbo.fn_GetGetsudo(REPLACE(CONVERT(varchar(10),DateAdd(m,-1,GETDATE()),120),'-','/'),@intKessan,@intGetudoFlg))
				END
				ELSE
				BEGIN	/* 在庫締年月が存在する場合 */
				    IF @intWork_Z = 0
					    /* 在庫ファイルが存在しない場合は在庫締年月+1ヶ月を使用する */
					    SET @vcrDateShime = REPLACE(CONVERT(varchar(7),DateAdd(m,1,CONVERT(datetime,@ShimeNengetsu + '/01')),120),'-','/')
				END

				/* 最新棚卸日の取得 */
				SET @vcrDateTana_Saishin = '0000/00/00'
				SELECT
				    @vcrDateTana_Saishin = ISNULL(MAX(年月日),'0000/00/00')
				FROM
				    G_棚卸F
				WHERE
				    企業CD = @vcrKigyo
				    AND 店舗CD = @vcrTenpo
				    AND 部門CD = @vcrBumon
				    AND 企業食材CD = @vcrSyokuzaiCd
		
			    /* 処理対象期間の取得 */
			    SELECT
			         @vcrGetsudo_From = 開始日
			        ,@vcrGetsudo_To = 終了日
			    FROM
			        dbo.fn_GetGetsudoHanni(@vcrDateShime,@intKessan,@intGetudoFlg)
			
			    /* 処理対象月最新棚卸日の取得 */
				SET @vcrDateTana = '0000/00/00'
			    SELECT
			        @vcrDateTana = ISNULL(MAX(年月日),'0000/00/00')
			    FROM
			        G_棚卸F
			    WHERE
				    企業CD = @vcrKigyo
				    AND 店舗CD = @vcrTenpo
				    AND 部門CD = @vcrBumon
				    AND 企業食材CD = @vcrSyokuzaiCd
			        AND 年月日 BETWEEN @vcrGetsudo_From
			        AND @vcrGetsudo_To

	/* 在庫締未処理時、前々月で在庫Fが存在する場合有り 2002/07/03 by nakamoto ---s */
				IF dbo.fn_GetGetsudo(@vcrDate,@intKessan,@intGetudoFlg) = @vcrDateShime 
					SET @TsukiKbn = 0		/* 当月 */
				ELSE
					IF dbo.fn_GetGetsudo(@vcrDate,@intKessan,@intGetudoFlg) = REPLACE(CONVERT(varchar(7),DateAdd(m,1,CONVERT(datetime,@vcrDateShime + '/01')),120),'-','/') 
						SET @TsukiKbn = 1	/* 翌月 */
					ELSE
						BEGIN
							SET @intError =  CONVERT(int,'4' + SUBSTRING(@vcrDateShime,1,4) + SUBSTRING(@vcrDateShime,6,2))		/* 前々月の締処理が行われていない */
							GOTO Error_RollBack
						END
	/* 在庫締未処理時、前々月で在庫Fが存在する場合有り 2002/07/03 by nakamoto ---e */

				UPDATE G_在庫F SET
					当月仕入入庫数 = 当月仕入入庫数 
					 - CASE WHEN @TsukiKbn = 0 THEN @vcrSu ELSE 0 END,
					当月仕入入庫金額 = 当月仕入入庫金額 
					 - CASE WHEN @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END,
					当月本部仕入入庫金額 = 当月本部仕入入庫金額 
					 - CASE WHEN @TsukiKbn = 0 THEN @vcrHonbuKin ELSE 0 END,
					翌月仕入入庫数 = 翌月仕入入庫数 
					 - CASE WHEN @TsukiKbn = 1 THEN @vcrSu ELSE 0 END,
					翌月仕入入庫金額 = 翌月仕入入庫金額 
					 - CASE WHEN @TsukiKbn = 1 THEN @vcrTenpoKin ELSE 0 END,
					翌月本部仕入入庫金額 = 翌月本部仕入入庫金額 
					 - CASE WHEN @TsukiKbn = 1 THEN @vcrHonbuKin ELSE 0 END,
					現在庫数 = 現在庫数 - CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrSu ELSE 0 END, 
					現在庫金額 = 現在庫金額 - CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrTenpoKin ELSE 0 END, 
					当月棚卸出庫数 = 当月棚卸出庫数 
					 - CASE WHEN @vcrDate <= @vcrDateTana AND @TsukiKbn = 0 THEN @vcrSu ELSE 0 END,
					当月棚卸出庫金額 = 当月棚卸出庫金額 
					 - CASE WHEN @vcrDate <= @vcrDateTana AND @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END,
					翌月棚卸出庫数 = 翌月棚卸出庫数 
					 - CASE WHEN @vcrDate <= @vcrDateTana_Saishin AND ((@TsukiKbn = 1) OR (@TsukiKbn = 0 AND '0000/00/00' = @vcrDateTana)) THEN @vcrSu ELSE 0 END,
					翌月棚卸出庫金額 = 翌月棚卸出庫金額 
					 - CASE WHEN @vcrDate <= @vcrDateTana_Saishin AND ((@TsukiKbn = 1) OR (@TsukiKbn = 0 AND '0000/00/00' = @vcrDateTana)) THEN @vcrTenpoKin ELSE 0 END,
					ﾕｰｻﾞID = @UserID,
					更新日付 = @varSysDate
				WHERE 企業CD = @vcrKigyo
				AND   店舗CD = @vcrTenpo
				AND   部門CD = @vcrBumon
				AND   企業食材CD = @vcrSyokuzaiCd
	
				IF @@error <> 0 GOTO Error_RollBack
	
				/* レコードデータの読込み */
				FETCH NEXT FROM csrKoushinSyokuzai 
				      INTO @vcrKigyo,
						   @vcrTenpo,
						   @vcrBumon,
						   @vcrSyokuzaiCd,
						   @vcrSu,
						   @vcrTenpoKin,
						   @vcrHonbuKin,
						   @vcrDate,
						   @vcrKbn,
						   @vcrKeihiKbn	/* Rev13.5.27 add */
			END
		END
	
		/* カーソルを閉じる */
		Close csrKoushinSyokuzai
			
		/* カーソルを削除 */
		DEALLOCATE csrKoushinSyokuzai	
	
	/* 在庫処理追加 2002/02/28 by yamamura ---e */
END

/* M_在庫ｺﾝﾄﾛｰﾙが存在する企業のみ在庫処理を行う 2002/04/11 by nakamoto ---e */
IF @intTuikaKbn=2
	SET @intKoshinKbn = 1
ELSE
	SET @intKoshinKbn = 0
	
	/* S_仕入伝票HF */
	IF @intTuikaKbn=1 or @intTuikaKbn=2
		/* 追加 */
		BEGIN
			/* S_仕入伝票HF存在ﾁｪｯｸ */
			SET @numChkCd = NULL
			SELECT 
				@numChkCd = 企業CD 
			FROM 
				S_仕入伝票HF
			WHERE 
				企業CD = @KigyoCd
			AND 企業伝票番号 = @KigyoDenpyoNo

			IF NOT @numChkCd IS NULL 
				RETURN 900
			
			/* 営業所CD取得 */
			IF @intTuikaKbn=2
			BEGIN
				SELECT @numEigyoCd = 営業所CD
				FROM M_仕入先営業所設定
				WHERE 企業CD = @KigyoCd AND 仕入先CD = @numShiireCd AND 店舗CD = @numTenpoCd
				IF @numEigyoCd IS NULL 
					SET @numEigyoCd = 0
			END

			SET @intError = 50				/* 実行番号のｾｯﾄ*/
			INSERT INTO S_仕入伝票HF (
						企業CD,
						企業伝票番号,
						元企業伝票番号,
						仕入先伝票番号,
						店舗CD,
						部門CD,
						仕入先CD,
						科目CD,
						発注日,
						仕入日,
						精算仕入日,
						検品区分,
						伝票区分,
						支払区分,
						仕入先営業所CD,
						店舗伝票合計金額,
						店舗伝票外税対象金額,
						店舗伝票外税消費税金額,
						伝票合計金額,
						伝票外税対象金額,
						伝票外税消費税金額,
						検品日時,
						更新ﾌﾗｸﾞ,
						伝票発行区分,
						備考,
						摘要設定,
						ﾕｰｻﾞID,
						更新日付)
			VALUES(
						@KigyoCd,
						@KigyoDenpyoNo,
						@numMotoKigyoDenpyoNo,
						@numShiireDenpyoNo,
						@numTenpoCd,
						@numBumonCd,
						@numShiireCd,
						@numKamokuCd,
						@varHattyuDate,
						@varShiireDate,
						@varSeisanDate,
						@intKenpinKbn,
						@intDenpyoKbn,
						@intShiharaiKbn,
						@numEigyoCd,
						@numTenpoTotalKingaku,
						@numTenpoSotozeiTaisyo,
						@numTenpoSyohizei,
						@numTotalKingaku,
						@numSotozeiTaisyo,
						@numSyohizei,
						@varSysDate,
						@intKoshinKbn,
						0,
						@DenpyoBikoH,
						@intTekiyoSettei,
						@UserID,
						@varSysDate)

			IF @@error <> 0 GOTO Error_RollBack

			IF @intTuikaKbn=1
			BEGIN	
				/* 入荷予定伝票HF */
				SET @intError = 65				/* 実行番号のｾｯﾄ*/
				UPDATE S_入出荷予定伝票HF SET
							検品ﾌﾗｸﾞ = 1,
							検品日時 = @varSysDate,
							ﾕｰｻﾞID = @UserID
				WHERE		企業CD = @KigyoCd
						AND	企業伝票番号 = @KigyoDenpyoNo
				
				IF @@error <> 0 GOTO Error_RollBack
			END
		END
		
	ELSE
		BEGIN

			/* S_仕入伝票HF存在ﾁｪｯｸ */
			SET @numChkCd = NULL
			SELECT 
				@numChkCd = 企業CD 
			FROM 
				S_仕入伝票HF
			WHERE 
				企業CD = @KigyoCd
			AND 企業伝票番号 = @KigyoDenpyoNo
			AND 更新日付 = @LastUpd

			IF @numChkCd IS NULL 
				RETURN 990

			/* 更新 */
			SET @intError = 55			/* 実行番号のｾｯﾄ*/
			IF @DenpyoBikoKbn = 1
			BEGIN
				UPDATE S_仕入伝票HF SET 
							精算仕入日 = @varSeisanDate,
							科目CD = @numKamokuCd,
							店舗伝票合計金額 = @numTenpoTotalKingaku,
							店舗伝票外税対象金額 = @numTenpoSotozeiTaisyo,
							店舗伝票外税消費税金額 = @numTenpoSyohizei,
							伝票合計金額 = @numTotalKingaku,
							伝票外税対象金額 = @numSotozeiTaisyo,
							伝票外税消費税金額 = @numSyohizei,
							検品日時 = @varSysDate,
							更新ﾌﾗｸﾞ = CASE WHEN 更新ﾌﾗｸﾞ=9 THEN 2 ELSE 更新ﾌﾗｸﾞ END,
							備考 = @DenpyoBikoH,
							ﾕｰｻﾞID = @UserID,
							更新日付 = @varSysDate
				WHERE		企業CD = @KigyoCd
						AND	企業伝票番号 = @KigyoDenpyoNo
			END
			ELSE
			BEGIN
				/* 備考表示が無い場合は備考を更新対象に含めない */
				UPDATE S_仕入伝票HF SET 
							精算仕入日 = @varSeisanDate,
							科目CD = @numKamokuCd,
							店舗伝票合計金額 = @numTenpoTotalKingaku,
							店舗伝票外税対象金額 = @numTenpoSotozeiTaisyo,
							店舗伝票外税消費税金額 = @numTenpoSyohizei,
							伝票合計金額 = @numTotalKingaku,
							伝票外税対象金額 = @numSotozeiTaisyo,
							伝票外税消費税金額 = @numSyohizei,
							検品日時 = @varSysDate,
							更新ﾌﾗｸﾞ = CASE WHEN 更新ﾌﾗｸﾞ=9 THEN 2 ELSE 更新ﾌﾗｸﾞ END,
							ﾕｰｻﾞID = @UserID,
							更新日付 = @varSysDate
				WHERE		企業CD = @KigyoCd
						AND	企業伝票番号 = @KigyoDenpyoNo
			END

			IF @@error <> 0 GOTO Error_RollBack

		END
	
		
	/*▼ 14. 2.20 仕入伝票ｻﾌﾞ, 入出荷予定伝票ｻﾌﾞ追加*/
	/* S_仕入伝票ｻﾌﾞHF存在ﾁｪｯｸ */
	SET @numChkCd = NULL
	SELECT 
		@numChkCd = 企業CD 
	FROM 
		S_仕入伝票ｻﾌﾞHF
	WHERE 
		企業CD = @KigyoCd
	AND 企業伝票番号 = @KigyoDenpyoNo

	IF @numChkCd IS NULL /*S_仕入伝票ｻﾌﾞHF存在しない*/
		BEGIN
			/* S_仕入伝票ｻﾌﾞHF作成 */
			INSERT INTO S_仕入伝票ｻﾌﾞHF (
					企業CD,
					企業伝票番号,
					配送ﾊﾟﾀｰﾝCD,
					消費税率,
					伝票内税消費税金額,
					店舗伝票内税消費税金額,
					ﾕｰｻﾞID,
					更新日付)
			VALUES(
					@KigyoCd,
					@KigyoDenpyoNo,
					@intHaisouPatternCD,
					@inSyouhizeiRate,
					0,
					0,
					@UserID,
					@varSysDate)
		END
	ELSE	/*S_仕入伝票ｻﾌﾞHF存在する*/
		BEGIN
			UPDATE S_仕入伝票ｻﾌﾞHF SET 
					消費税率 = @inSyouhizeiRate,
					ﾕｰｻﾞID = @UserID,
					更新日付 = @varSysDate
			WHERE	企業CD = @KigyoCd
			AND		企業伝票番号 = @KigyoDenpyoNo
		END
	
	/* 出荷ﾁｪｯｸ */
	SET @numChkCd = NULL
	SELECT 
		@numChkCd = 出荷確定ﾌﾗｸﾞ
	FROM 
		S_入出荷予定伝票HF
	WHERE 
		企業CD = @KigyoCd
	AND 企業伝票番号 = @KigyoDenpyoNo

	IF @numChkCd = 0 /*出荷確定ﾌﾗｸﾞ=0*/
		BEGIN
			/* S_入出荷予定伝票ｻﾌﾞHF存在ﾁｪｯｸ */
			SET @numChkCd = NULL
			SELECT 
				@numChkCd = 企業CD 
			FROM 
				S_入出荷予定伝票ｻﾌﾞHF
			WHERE 
				企業CD = @KigyoCd
			AND 企業伝票番号 = @KigyoDenpyoNo

			IF @numChkCd IS NULL /*S_入出荷予定伝票ｻﾌﾞHF存在しない*/
				BEGIN
				IF @inSyouhizeiRate <> @intSyouhizeiRateNow
					BEGIN
							/* S_仕入伝票ｻﾌﾞHF作成 */
							INSERT INTO S_入出荷予定伝票ｻﾌﾞHF (
									企業CD,
									企業伝票番号,
									配送ﾊﾟﾀｰﾝCD,
									消費税率,
									伝票内税消費税金額,
									店舗伝票内税消費税金額,
									ﾕｰｻﾞID,
									更新日付)
							VALUES(
									@KigyoCd,
									@KigyoDenpyoNo,
									@intHaisouPatternCD,
									@inSyouhizeiRate,
									0,
									0,
									@UserID,
									@varSysDate)
					END
				END	
			ELSE	/*S_入出荷予定伝票ｻﾌﾞHF存在する*/
				BEGIN
					UPDATE S_入出荷予定伝票ｻﾌﾞHF SET 
							消費税率 = @inSyouhizeiRate,
							ﾕｰｻﾞID = @UserID,
							更新日付 = @varSysDate
					WHERE	企業CD = @KigyoCd
					AND		企業伝票番号 = @KigyoDenpyoNo
				END
		END
	/* ▲14. 2.20 仕入伝票ｻﾌﾞ, 入出荷予定伝票ｻﾌﾞ追加*/

	/* S_仕入伝票MF */
	SET @intLoopCnt=0
	SET @intunCnt=0

	WHILE @intLoopCnt<6
	BEGIN
		SET @intStartNo = @intLoopCnt * 70 + 1
		SET @intStartNo2 = @intLoopCnt * 32 + 1
        SET @intStartNo3 = @intLoopCnt * 60 + 1

		/* S_仕入伝票MF用変数SET */
		SET @intTuikaKbn=CONVERT(int,SUBSTRING(@DenpyoKingakuM,@intStartNo2,1))				/* 追加ﾌﾗｸﾞ */
		SET @numRowNo=CONVERT(int,SUBSTRING(@DenpyoKingakuM,@intStartNo2+1,2))-@intunCnt	/* 行番号 */
	  /*SET @numKigyoSyokuzaiCd=CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo,13))*/		/* 企業食材CD */
	  /*SET @numGyotaiSyokuzaiCd=CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+13,13))*/	/* 業者食材CD */
	    SET @numKigyoSyokuzaiCd=REPLACE(SUBSTRING(@DenpyoDataM,@intStartNo,13),' ','')		/* 企業食材CD */
	    SET @numGyotaiSyokuzaiCd=REPLACE(SUBSTRING(@DenpyoDataM,@intStartNo+13,13),' ','')	/* 業者食材CD */
		SET @numHattyuSu=CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+26,11))/1000	/* 発注数量 */
		SET @numSyukkaSu=CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+37,11))/1000	/* 出荷数量 */
		SET @numTanka=CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+48,9))/100			/* 単価 */
		SET @numTenpoTanka=CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+57,9))/100	/* 店舗単価 */
		SET @intTekiyoCd=CONVERT(int,SUBSTRING(@DenpyoDataM,@intStartNo+66,4))              /* 摘要CD */
		SET @numShiireSu=CONVERT(numeric,SUBSTRING(@DenpyoKingakuM,@intStartNo2+3,11))/1000	/* 仕入数量 */
		SET @intKingaku=CONVERT(numeric,SUBSTRING(@DenpyoKingakuM,@intStartNo2+14,9))		/* 金額 */
		SET @intTenpoKingaku=CONVERT(numeric,SUBSTRING(@DenpyoKingakuM,@intStartNo2+23,9))	/* 店舗金額 */
		SET @varTekiyoMongon=REPLACE(CONVERT(varchar(60),SUBSTRING(CONVERT(TEXT,@DenpyoTekiyoM),@intStartNo3,60)),' ','')	/* 摘要文言 */
		SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')						/* SYSTEM日付取得 */

		IF @intTuikaKbn=9 BREAK		/*データがない場合*/

		IF @intTuikaKbn=1 OR @intTuikaKbn=2
			BEGIN
				/*仕入数が0の明細は追加しない*/
--				IF @intTuikaKbn=2 AND @numShiireSu=0
--					SET @intunCnt=@intunCnt+1
--				ELSE
				/* 追加 */
				BEGIN
					SET @intError = 70			/* 実行番号のｾｯﾄ*/
					INSERT INTO S_仕入伝票MF (
								企業CD,
								企業伝票番号,
								行番号,
								企業食材CD,
								業者食材CD,
								発注数量,
								出荷数量,
								仕入数量,
								店舗仕入単価,
								店舗仕入金額,
								仕入単価,
								仕入金額,
								摘要CD,
								摘要文言,
								ﾕｰｻﾞID,
								更新日付)
					VALUES(
								@KigyoCd,
								@KigyoDenpyoNo,
								@numRowNo,
								@numKigyoSyokuzaiCd,
								@numGyotaiSyokuzaiCd,
								@numHattyuSu,
								@numSyukkaSu,
								@numShiireSu,
								@numTenpoTanka,
								@intTenpoKingaku,
								@numTanka,
								@intKingaku,
								@intTekiyoCd,
								@varTekiyoMongon,
								@UserID,
								@varSysDate)
					
					IF @@error <> 0 GOTO Error_RollBack
				
				END
			END
		ELSE
			/* 更新 */
			BEGIN
				SET @intError = 75			/* 実行番号のｾｯﾄ*/
				UPDATE S_仕入伝票MF SET 
							仕入数量 = @numShiireSu,
							店舗仕入単価 = @numTenpoTanka,
							店舗仕入金額 = @intTenpoKingaku,
							仕入単価 = @numTanka,
							仕入金額 = @intKingaku,
							ﾕｰｻﾞID = @UserID,
							更新日付 = @varSysDate
				WHERE		企業CD = @KigyoCd		
						AND	企業伝票番号 = @KigyoDenpyoNo
						AND	行番号 = @numRowNo
				
				IF @@error <> 0 GOTO Error_RollBack
			END

		SET @intLoopCnt=@intLoopCnt+1	/* ﾙｰﾌﾟｶｳﾝﾄ */
	END

/* M_在庫ｺﾝﾄﾛｰﾙが存在する企業のみ在庫処理を行う 2002/04/11 by nakamoto ---s */
IF @intZaikoFlg = 1
	BEGIN
		/* 在庫処理追加 2002/02/28 by yamamura ---s */
		/* 在庫調整(追加) */
		DECLARE csrKoushinSyokuzai CURSOR FOR 
		SELECT S_仕入伝票HF.企業CD,S_仕入伝票HF.店舗CD,S_仕入伝票HF.部門CD,S_仕入伝票MF.企業食材CD,
			仕入数量,店舗仕入金額,仕入金額,S_仕入伝票MF.店舗仕入単価,S_仕入伝票MF.仕入単価,
			S_仕入伝票HF.精算仕入日,S_仕入伝票HF.伝票区分
			,M_科目.経費区分	/* Rev13.5.27 add */
		FROM 	S_仕入伝票MF 
		INNER JOIN S_仕入伝票HF
			ON S_仕入伝票MF.企業CD = S_仕入伝票HF.企業CD AND S_仕入伝票MF.企業伝票番号 = S_仕入伝票HF.企業伝票番号
		LEFT JOIN M_在庫ｺﾝﾄﾛｰﾙ
			ON S_仕入伝票HF.企業CD=M_在庫ｺﾝﾄﾛｰﾙ.企業CD 
		LEFT JOIN M_科目 
			ON S_仕入伝票HF.企業CD=M_科目.企業CD 
			AND S_仕入伝票HF.科目CD=M_科目.科目CD 		 
		WHERE S_仕入伝票HF.企業CD = @KigyoCd AND S_仕入伝票HF.企業伝票番号 IN (@KigyoDenpyoNo) 
		ORDER BY S_仕入伝票HF.企業CD,S_仕入伝票HF.店舗CD,S_仕入伝票HF.部門CD,S_仕入伝票HF.精算仕入日,S_仕入伝票MF.企業食材CD

		/* カーソルのオープン */
		OPEN csrKoushinSyokuzai	
	
		/* レコードデータの読込み */
		FETCH NEXT FROM csrKoushinSyokuzai 
		      INTO @vcrKigyo,
				   @vcrTenpo,
				   @vcrBumon,
				   @vcrSyokuzaiCd,
				   @vcrSu,
				   @vcrTenpoKin,
				   @vcrHonbuKin,
				   @vcrTenpoTan,
				   @vcrHonbuTan,
				   @vcrDate,
				   @vcrKbn,
				   @vcrKeihiKbn	/* Rev13.5.27 add */

		/* 対象食材がある場合のみ処理 */
		IF @@FETCH_STATUS <> -1 
		BEGIN
			/* 取得件数分繰り返す */
			WHILE @@FETCH_STATUS <> -1
			BEGIN
				/* 返品 */
				IF @vcrKbn = 1
					BEGIN
						SET @vcrSu = -1 * @vcrSu
						SET @vcrTenpoKin = -1 * @vcrTenpoKin
						SET @vcrHonbuKin = -1 * @vcrHonbuKin
					END

			   	/* Rev13.5.27 add-start */
				/* 経費区分在庫計上区分=0（計上しない）の場合、経費科目は数量・金額を更新しない */
				IF @vcrKeihiKeijoKbn = 0 and @vcrKeihiKbn = 1
					BEGIN
						SET @vcrSu = 0
						SET @vcrTenpoKin = 0
						SET @vcrHonbuKin = 0
					END
			   	/* Rev13.5.27 add-end */

				/* 在庫ﾌｧｲﾙ存在ﾁｪｯｸ */
				SET @intWork_Z = 0
				SET @vcrDateShime = 0
				SELECT
				    @intWork_Z = COUNT(*)
				   ,@vcrDateShime = MAX(年月)
				FROM
				    G_在庫F
				WHERE
				    企業CD = @vcrKigyo
				    AND 店舗CD = @vcrTenpo
				    AND 部門CD = @vcrBumon
				    AND 企業食材CD = @vcrSyokuzaiCd
			
				IF @ShimeNengetsu IS NULL OR @ShimeNengetsu = ''
				BEGIN
					/* 在庫締年月が存在しない場合 */
				    IF @intWork_Z = 0
						/* 在庫ファイルが存在しない場合はシステム日付-1ヶ月を使用する */
					    SET @vcrDateShime = CONVERT(varchar(7),dbo.fn_GetGetsudo(REPLACE(CONVERT(varchar(10),DateAdd(m,-1,GETDATE()),120),'-','/'),@intKessan,@intGetudoFlg))
				END
				ELSE
				BEGIN
					/* 在庫締年月が存在する場合 */
				    IF @intWork_Z = 0
					    /* 在庫ファイルが存在しない場合は在庫締年月+1ヶ月を使用する */
					    SET @vcrDateShime = REPLACE(CONVERT(varchar(7),DateAdd(m,1,CONVERT(datetime,@ShimeNengetsu + '/01')),120),'-','/')
				END


	/* 在庫締未処理時、前々月で在庫Fが存在する場合有り 2002/07/03 by nakamoto ---s */
				IF dbo.fn_GetGetsudo(@vcrDate,@intKessan,@intGetudoFlg) = @vcrDateShime 
					SET @TsukiKbn = 0		/* 当月 */
				ELSE
					IF dbo.fn_GetGetsudo(@vcrDate,@intKessan,@intGetudoFlg) = REPLACE(CONVERT(varchar(7),DateAdd(m,1,CONVERT(datetime,@vcrDateShime + '/01')),120),'-','/') 
						SET @TsukiKbn = 1	/* 翌月 */
					ELSE
						BEGIN
							SET @intError =  CONVERT(int,'4' + SUBSTRING(@vcrDateShime,1,4) + SUBSTRING(@vcrDateShime,6,2))		/* 前々月の締処理が行われていない */
							GOTO Error_RollBack
						END
	/* 在庫締未処理時、前々月で在庫Fが存在する場合有り 2002/07/03 by nakamoto ---e */

				/* 存在しない場合 */
				IF @intWork_Z = 0
				BEGIN
					INSERT INTO G_在庫F(
						企業CD,店舗CD,部門CD,企業食材CD,年月,
						当月仕入入庫数,当月仕入入庫金額,翌月仕入入庫数,翌月仕入入庫金額,現在庫数,現在庫金額,現移動平均単価,
						当月末最終仕入日,当月末本部最終仕入単価,当月末最終仕入単価,当月本部仕入入庫金額,
						翌月末最終仕入日,翌月末本部最終仕入単価,翌月末最終仕入単価,翌月本部仕入入庫金額,ﾕｰｻﾞID,更新日付)
					VALUES(
						@vcrKigyo,@vcrTenpo,@vcrBumon,@vcrSyokuzaiCd,@vcrDateShime,
						CASE WHEN @TsukiKbn = 0 THEN @vcrSu ELSE 0 END,
						CASE WHEN @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END,
						CASE WHEN @TsukiKbn = 1 THEN @vcrSu ELSE 0 END,
						CASE WHEN @TsukiKbn = 1 THEN @vcrTenpoKin ELSE 0 END,
						@vcrSu,@vcrTenpoKin,ROUND((CASE WHEN @vcrSu = 0 THEN 0 ELSE @vcrTenpoKin / @vcrSu END), 2),
						/* Rev13.5.27 edit-start バグ修正*/
						/*@vcrDate,@vcrHonbuTan,@vcrTenpoTan,CASE WHEN @TsukiKbn = 0 THEN @vcrHonbuKin ELSE 0 END, */
						CASE WHEN @TsukiKbn = 0 THEN @vcrDate ELSE NULL END,
						--CASE WHEN @TsukiKbn = 0 THEN @vcrHonbuTan ELSE 0 END,
						@vcrHonbuTan,
						--CASE WHEN @TsukiKbn = 0 THEN @vcrTenpoTan ELSE 0 END,
						@vcrTenpoTan,
						CASE WHEN @TsukiKbn = 0 THEN @vcrHonbuKin ELSE 0 END,
						/* Rev13.5.27 edit-end バグ修正*/
						@vcrDate,@vcrHonbuTan,@vcrTenpoTan,CASE WHEN @TsukiKbn = 1 THEN @vcrHonbuKin ELSE 0 END,
						@UserID,@varSysDate)
				END
				ELSE
				BEGIN
					/* 最新棚卸日の取得 */
					SET @vcrDateTana_Saishin = '0000/00/00'
					SELECT
					    @vcrDateTana_Saishin = ISNULL(MAX(年月日),'0000/00/00')
					FROM
					    G_棚卸F
					WHERE
					    企業CD = @vcrKigyo
					    AND 店舗CD = @vcrTenpo
					    AND 部門CD = @vcrBumon
					    AND 企業食材CD = @vcrSyokuzaiCd
			
				    /* 処理対象期間の取得 */
				    SELECT
				         @vcrGetsudo_From = 開始日
				        ,@vcrGetsudo_To = 終了日
				    FROM
				        dbo.fn_GetGetsudoHanni(@vcrDateShime,@intKessan,@intGetudoFlg)
				
				    /* 処理対象月最新棚卸日の取得 */
					SET @vcrDateTana = '0000/00/00'
				    SELECT
				        @vcrDateTana = ISNULL(MAX(年月日),'0000/00/00')
				    FROM
				        G_棚卸F
				    WHERE
					    企業CD = @vcrKigyo
					    AND 店舗CD = @vcrTenpo
					    AND 部門CD = @vcrBumon
					    AND 企業食材CD = @vcrSyokuzaiCd
				        AND 年月日 BETWEEN @vcrGetsudo_From
				        AND @vcrGetsudo_To

					UPDATE G_在庫F SET
						当月仕入入庫数 = 当月仕入入庫数 
						 + CASE WHEN @TsukiKbn = 0 THEN @vcrSu ELSE 0 END,
						当月仕入入庫金額 = 当月仕入入庫金額 
						 + CASE WHEN @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END,
						当月本部仕入入庫金額 = 当月本部仕入入庫金額 
						 + CASE WHEN @TsukiKbn = 0 THEN @vcrHonbuKin ELSE 0 END,
						翌月仕入入庫数 = 翌月仕入入庫数 
						 + CASE WHEN @TsukiKbn = 1 THEN @vcrSu ELSE 0 END,
						翌月仕入入庫金額 = 翌月仕入入庫金額 
						 + CASE WHEN @TsukiKbn = 1 THEN @vcrTenpoKin ELSE 0 END,
						翌月本部仕入入庫金額 = 翌月本部仕入入庫金額 
						 + CASE WHEN @TsukiKbn = 1 THEN @vcrHonbuKin ELSE 0 END,
						現在庫数 = 現在庫数 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrSu ELSE 0 END, 
						現在庫金額 = 現在庫金額 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrTenpoKin ELSE 0 END,
						現移動平均単価 =  ROUND((CASE WHEN (現在庫数 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrSu ELSE 0 END) = 0 THEN 0
							ELSE (現在庫金額 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrTenpoKin ELSE 0 END)
							/ (現在庫数 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrSu ELSE 0 END) END),2),
						当月棚卸出庫数 = 当月棚卸出庫数 
						 + CASE WHEN @vcrDate <= @vcrDateTana AND @TsukiKbn = 0 THEN @vcrSu ELSE 0 END,
						当月棚卸出庫金額 = 当月棚卸出庫金額 
						 + CASE WHEN @vcrDate <= @vcrDateTana AND @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END,
						翌月棚卸出庫数 = 翌月棚卸出庫数 
						 + CASE WHEN @vcrDate <= @vcrDateTana_Saishin AND ((@TsukiKbn = 1) OR (@TsukiKbn = 0 AND '0000/00/00' = @vcrDateTana)) THEN @vcrSu ELSE 0 END,
						翌月棚卸出庫金額 = 翌月棚卸出庫金額 
						 + CASE WHEN @vcrDate <= @vcrDateTana_Saishin AND ((@TsukiKbn = 1) OR (@TsukiKbn = 0 AND '0000/00/00' = @vcrDateTana)) THEN @vcrTenpoKin ELSE 0 END,
						当月末最終仕入日 = CASE WHEN @TsukiKbn = 0 THEN 
							CASE WHEN CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END
								 <= @vcrDate THEN @vcrDate ELSE 当月末最終仕入日 END ELSE 当月末最終仕入日 END,
						当月末本部最終仕入単価 = CASE WHEN  @TsukiKbn = 0 THEN 
							CASE WHEN CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END
								 <= @vcrDate THEN @vcrHonbuTan ELSE 当月末本部最終仕入単価 END ELSE 当月末本部最終仕入単価 END,
						当月末最終仕入単価 = CASE WHEN  @TsukiKbn = 0 THEN 
							CASE WHEN CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END
								 <= @vcrDate THEN @vcrTenpoTan ELSE 当月末最終仕入単価 END ELSE 当月末最終仕入単価 END,
						翌月末最終仕入日 = CASE WHEN 
							CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END
								 <= @vcrDate THEN @vcrDate ELSE 翌月末最終仕入日 END,
						翌月末本部最終仕入単価 = CASE WHEN 
							CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END
								 <= @vcrDate THEN @vcrHonbuTan ELSE 翌月末本部最終仕入単価 END,
						翌月末最終仕入単価 = CASE WHEN 
							CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END
								 <= @vcrDate THEN @vcrTenpoTan ELSE 翌月末最終仕入単価 END,
						ﾕｰｻﾞID = @UserID,
						更新日付 = @varSysDate
					WHERE 企業CD = @vcrKigyo
					AND   店舗CD = @vcrTenpo
					AND   部門CD = @vcrBumon
					AND   企業食材CD = @vcrSyokuzaiCd
				END	

				IF @@error <> 0 GOTO Error_RollBack

			   	/* Rev13.5.27 add-start */
			   	/* 単価計算区分2=1（店舗単位）の場合、他部門の最終仕入単価情報を更新 */
				IF @vcrTankaKbnS = 1
					BEGIN
						UPDATE G_在庫F SET
							当月末最終仕入日 = CASE WHEN @TsukiKbn = 0 THEN 
								CASE WHEN CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END
									 <= @vcrDate THEN @vcrDate ELSE 当月末最終仕入日 END ELSE 当月末最終仕入日 END,
							当月末本部最終仕入単価 = CASE WHEN  @TsukiKbn = 0 THEN 
								CASE WHEN CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END
									 <= @vcrDate THEN @vcrHonbuTan ELSE 当月末本部最終仕入単価 END ELSE 当月末本部最終仕入単価 END,
							当月末最終仕入単価 = CASE WHEN  @TsukiKbn = 0 THEN 
								CASE WHEN CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END
									 <= @vcrDate THEN @vcrTenpoTan ELSE 当月末最終仕入単価 END ELSE 当月末最終仕入単価 END,
							翌月末最終仕入日 = CASE WHEN 
								CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END
									 <= @vcrDate THEN @vcrDate ELSE 翌月末最終仕入日 END,
							翌月末本部最終仕入単価 = CASE WHEN 
								CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END
									 <= @vcrDate THEN @vcrHonbuTan ELSE 翌月末本部最終仕入単価 END,
							翌月末最終仕入単価 = CASE WHEN 
								CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END
									 <= @vcrDate THEN @vcrTenpoTan ELSE 翌月末最終仕入単価 END,
							ﾕｰｻﾞID = @UserID,
							更新日付 = @varSysDate
						WHERE 企業CD = @vcrKigyo
						AND   店舗CD = @vcrTenpo
						AND   部門CD <> @vcrBumon
						AND   企業食材CD = @vcrSyokuzaiCd
						
						IF @@error <> 0 GOTO Error_RollBack
					END
			   	/* Rev13.5.27 add-end */

	
				/* レコードデータの読込み */
				FETCH NEXT FROM csrKoushinSyokuzai 
				      INTO @vcrKigyo,
						   @vcrTenpo,
						   @vcrBumon,
						   @vcrSyokuzaiCd,
						   @vcrSu,
						   @vcrTenpoKin,
						   @vcrHonbuKin,
						   @vcrTenpoTan,
						   @vcrHonbuTan,
						   @vcrDate,
						   @vcrKbn,
						   @vcrKeihiKbn	/* Rev13.5.27 add */
			END
		END

	END

	/* カーソルを閉じる */
	Close csrKoushinSyokuzai
		
	/* カーソルを削除 */
	DEALLOCATE csrKoushinSyokuzai	

	/* 在庫処理追加 2002/02/28 by yamamura ---e */

/* M_在庫ｺﾝﾄﾛｰﾙが存在する企業のみ在庫処理を行う 2002/04/11 by nakamoto ---e */

	COMMIT TRANSACTION		/* コミット */
	RETURN 0

/* エラー時処理 */
Error_RollBack:
	ROLLBACK TRANSACTION	/* ロールバック */

	RETURN @intError

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

