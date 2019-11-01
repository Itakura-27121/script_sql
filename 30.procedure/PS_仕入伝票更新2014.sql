SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP PROCEDURE PS_仕入伝票更新2014
GO

CREATE  PROCEDURE PS_仕入伝票更新2014
	 @KigyoCd int					/* 企業CD */
	,@KigyoDenpyoNo int				/* 企業伝票番号 */
	,@DenpyoDataH varchar(99)		/* 元企業伝票番号(8),店舗CD(4),部門CD(4),仕入先CD(8),科目CD(8)
									   仕入日(10),精算仕入日(10),伝票区分(1),支払区分(1),営業所CD(3),
									   発注日(10),仕入先伝票番号(8),検品区分(1),摘要設定(1),配送ﾊﾟﾀｰﾝCD(4),消費税率(2,1),伝票内税消費税金額(8),店舗伝票内税消費税金額(8)
									   伝票内税消費税金額(8),店舗伝票内税消費税金額(8)*/
	,@DenpyoKingakuH varchar(55)	/* 追加ﾌﾗｸﾞ(1),合計金額(8,1),外税対象金額(8,1),外税消費税金額(8,1),店舗合計金額(8,1),店舗外税対象金額(8,1),店舗外税消費税金額(8,1)*/
	,@DenpyoBikoKbn varchar(1)		/* 備考表示区分 */
    ,@DenpyoBikoH varchar(100)      /* 企業側備考(100) */
	,@DenpyoDataM varchar(1568)		/* 企業食材CD(13),業者食材CD(13),発注数量(10,1),出荷数量(10,1),単価(9),店舗単価(9),摘要CD(4)
	                                   発注書兼納品書No(12,0),実施日(10),食種名(30),提供時間CD(8,0),料理名(60),小分け行番号(2) */
	,@DenpyoKingakuM varchar(288)	/* 追加ﾌﾗｸﾞ(1),行番号(2),仕入数量(10,1),金額(8,1),店舗金額(8,1) */
	,@DenpyoTekiyoM varchar(360)    /* 摘要文言(60)*/
	,@UserID varchar(8)				/* ﾕｰｻﾞID */
	,@LastUpd varchar(19)			/* 最終更新日付*/

AS
/************************************************************************
 *  オブジェクト: [PS_仕入伝票更新]
 *  機能概要    : S_仕入伝票(HF,MF)の追加・更新
 *  引数        : @KigyoCd        : 企業CD
 *              : @KigyoDenpyoNo  : 企業伝票番号
 *              : @DenpyoDataH    : ﾍｯﾀﾞｰﾃﾞｰﾀ           （※詳細は↑参照）
 *              : @DenpyoKingakuH : ﾍｯﾀﾞｰﾃﾞｰﾀ（更新）   （※詳細は↑参照）
 *              : @DenpyoBikoKbn  : 備考表示区分
 *              : @DenpyoBikoH    : 企業側備考
 *              : @DenpyoDataM    : 明細ﾃﾞｰﾀ            （※詳細は↑参照）
 *              : @DenpyoKingakuM : 明細ﾃﾞｰﾀ（更新）    （※詳細は↑参照）
 *              : @DenpyoTekiyoM  : 摘要文言
 *              : @UserID         : ﾕｰｻﾞID
 *              : @LastUpd        : 最終更新日付
 *  戻り値      : エラーコード（正常時０）
 *  備考        : 参照：PS_仕入伝票更新.sql
 *  更新履歴    : Rev 14.2.20  新規作成 by 安田
 *              : Rev 14.12.10 伝票訂正時、S_入出荷予定伝票はUpdateのみとしINSERTはしないように修正 by 森川
 *              : Rev 15.10.28 No.15_062 棚卸評価単価の計上仕様改善 G_在庫Fの更新方法修正 by 吉村
 *              : Rev 16.6.2   No.16_007 ホンダ開発(#208) by 藤本
 *              : Rev 16.10.13 既存伝票データで[G_在庫F]更新時のSQLを修正
 *				（ISNULLの[前月末最終仕入単価][前月末本部最終仕入単価]が逆になっているので修正） by 森川
 *              : Rev 18.6.15  No.18_029  【ウオクニ様対応含む】使用日対応(s-856)対応 by 石川
 ************************************************************************/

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
DECLARE @intSoftomFlg	int         	/* ソフメリ対象企業ﾌﾗｸﾞ */
DECLARE @intUsingDayFlg	int         	/* 使用日利用フラグ */
DECLARE @intKowakeNyuryokuRiyouFlg	int /* 小分け入力利用フラグ */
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

/* S_仕入伝票MF用変数 */
DECLARE @intStartNo				int 			/* 開始位置 */
DECLARE @intStartNo2			int 			/* 開始位置 */
DECLARE @intStartNo3			int 			/* 開始位置 */
DECLARE @numRowNo				int				/* 行番号 */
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
DECLARE @vcrKeihiKeijoKbn	int		   	/* 経費科目在庫計上区分(0:計上しない、1:計上する) */
DECLARE @vcrKeihiKbn		int	    	/* 経費区分			   (0:仕入、	  1:経費) */
DECLARE @vcrTankaKbnS		int	    	/* 単価計算区分2	   (0:部門単位、  1:店舗単位) */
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

/* S_仕入伝票ｻﾌﾞHF用変数 */
DECLARE @monHaisouPattern			money    		/* 配送ﾊﾟﾀｰﾝCD */
DECLARE @monSyouhizeiritu			money    		/* 消費税率 */
DECLARE @numUtizeiSyouhizei			numeric(8,0)    /* 伝票内税消費税金額 */
DECLARE @numTenpoUtizeiSyouhizei	numeric(8,0)    /* 店舗伝票内税消費税金額 */
DECLARE @intSyukkaFlg				int				 /* 出荷確定ﾌﾗｸﾞ */

DECLARE @numHacchushoKenNohinshoNo  numeric(12,0)   /* 発注書兼納品書No */
DECLARE @varJisshiDate              varchar(10)     /* 実施日 */
DECLARE @varShokusyuName            varchar(30)     /* 食種名 */
DECLARE @numTeikyoTimeCode          numeric(8,0)    /* 提供時間CD */         
DECLARE @varRyoriName               varchar(60)     /* 料理名 */
DECLARE @numKowakeRecNum            numeric(2,0)    /* 小分け号番号 */         

/* S_入出荷予定伝票用変数 */
DECLARE @intTuikaKbn_NyuShukkaYotei	int				/* 入出荷予定伝票用追加区分（新規伝票か訂正伝票かを判断 0:新規 1:更新） */

/* 在庫調整(追加)用変数 */
DECLARE @vcrDate_Prev	varchar(10)					/* 精算仕入日(更新前) */
DECLARE @TsukiKbn_Prev	int							/* 月区分(更新前) (0:当月,1:翌月) */

DECLARE @intUpdateTypeOfLastShiire	int				/* 最終仕入更新区分 (0:更新なし、1:今回データで更新、2:既存仕入伝票データで更新) */
DECLARE @vcrGetsudoNext_From		varchar(10)     /* 翌月度範囲(From) */
DECLARE @vcrGetsudoNext_To 			varchar(10)     /* 翌月度範囲(TO) */
DECLARE @vcrTouLastShiireDate		varchar(10)		/* 当月末最終仕入日 */
DECLARE @vcrTouLastHonbuTanka		money			/* 当月末本部最終仕入単価 */
DECLARE @vcrTouLastTenpoTanka		money			/* 当月末最終仕入単価 */
DECLARE @vcrYokuLastShiireDate		varchar(10)		/* 翌月末最終仕入日 */
DECLARE @vcrYokuLastHonbuTanka		money			/* 翌月末本部最終仕入単価 */
DECLARE @vcrYokuLastTenpoTanka		money			/* 翌月末最終仕入単価 */


/*------------------*/
/*	 	処理		*/
/*------------------*/


/* S_仕入伝票HF用変数SET */
SET @numMotoKigyoDenpyoNo	= CONVERT(numeric,SUBSTRING(@DenpyoDataH,1,8))		/* 元企業伝票番号 */
SET @numTenpoCd				= CONVERT(numeric,SUBSTRING(@DenpyoDataH,9,4))		/* 店舗CD */
SET @numBumonCd				= CONVERT(numeric,SUBSTRING(@DenpyoDataH,13,4))		/* 部門CD */
SET @numShiireCd			= CONVERT(numeric,SUBSTRING(@DenpyoDataH,17,8))		/* 仕入先CD */
SET @numKamokuCd			= CONVERT(numeric,SUBSTRING(@DenpyoDataH,25,8))		/* 科目CD */
SET @varShiireDate			= SUBSTRING(@DenpyoDataH,33,10)						/* 仕入日 */
SET @varSeisanDate			= SUBSTRING(@DenpyoDataH,43,10)						/* 精算仕入日 */
SET @intDenpyoKbn			= CONVERT(int,SUBSTRING(@DenpyoDataH,53,1))			/* 伝票区分 */
SET @intShiharaiKbn			= CONVERT(int,SUBSTRING(@DenpyoDataH,54,1))			/* 支払区分 */
SET @numEigyoCd				= CONVERT(int,SUBSTRING(@DenpyoDataH,55,3))			/* 営業所CD */
SET @varHattyuDate			= REPLACE(SUBSTRING(@DenpyoDataH,58,10),' ','')		/* 発注日 */
SET @numShiireDenpyoNo		= CONVERT(numeric,SUBSTRING(@DenpyoDataH,68,8))		/* 仕入先伝票番号 */
SET @intKenpinKbn			= CONVERT(int,SUBSTRING(@DenpyoDataH,76,1))			/* 検品区分 */
SET @intTuikaKbn			= CONVERT(int,SUBSTRING(@DenpyoKingakuH,1,1))		/* 追加ﾌﾗｸﾞ */
SET @numTotalKingaku		= CONVERT(numeric,SUBSTRING(@DenpyoKingakuH,2,9))	/* 合計金額 */
SET @numSotozeiTaisyo		= CONVERT(numeric,SUBSTRING(@DenpyoKingakuH,11,9))	/* 外税対象金額 */
SET @numSyohizei			= CONVERT(numeric,SUBSTRING(@DenpyoKingakuH,20,9))	/* 外税消費税金額 */
SET @numTenpoTotalKingaku	= CONVERT(numeric,SUBSTRING(@DenpyoKingakuH,29,9))	/* 合計金額 */
SET @numTenpoSotozeiTaisyo	= CONVERT(numeric,SUBSTRING(@DenpyoKingakuH,38,9))	/* 外税対象金額 */
SET @numTenpoSyohizei		= CONVERT(numeric,SUBSTRING(@DenpyoKingakuH,47,9))	/* 外税消費税金額 */
SET @intTekiyoSettei		= CONVERT(int,SUBSTRING(@DenpyoDataH,77,1))			/* 摘要設定 */

/* S_仕入伝票ｻﾌﾞHF用変数SET */
SET @monHaisouPattern		= CONVERT(int,SUBSTRING(@DenpyoDataH,78,4))			/* 配送ﾊﾟﾀｰﾝCD */
SET @monSyouhizeiritu		= CONVERT(int,SUBSTRING(@DenpyoDataH,82,2))			/* 消費税率 */
SET @numUtizeiSyouhizei		= CONVERT(int,SUBSTRING(@DenpyoDataH,84,8))			/* 伝票内税消費税金額 */
SET @numTenpoUtizeiSyouhizei= CONVERT(int,SUBSTRING(@DenpyoDataH,92,8))			/* 店舗伝票内税消費税金額 */

/* ■M_企業存在ﾁｪｯｸ */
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

/* ■M_店舗存在ﾁｪｯｸ  */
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

/*■ M_部門存在ﾁｪｯｸ */
IF @numBumonCd <> 0
BEGIN
	SET @numChkCd = NULL
	SELECT 
		@numChkCd = 部門CD 
	FROM 
		M_部門 
	WHERE 
		部門CD = @numBumonCd
	AND 企業CD = @KigyoCd
	AND 店舗CD = @numTenpoCd
	
	IF @numChkCd IS NULL 
		RETURN 300 
END

/* ■M_仕入先存在ﾁｪｯｸ */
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
	/* ■M_科目存在ﾁｪｯｸ */
	SET @numChkCd = NULL
	SELECT 
		@numChkCd = 科目CD 
	FROM 
		M_科目 
	WHERE 
		科目CD = @numKamokuCd
	AND 企業CD = @KigyoCd
	
	IF @numChkCd IS NULL 
		RETURN 500
END
	
/* ■S_買掛締Fﾁｪｯｸ */
SET @strKaikake = ''
SELECT 
	@strKaikake = 買掛締年月日 
FROM 
	VK_買掛制御日
WHERE 
	仕入先CD = @numShiireCd
AND 企業CD = @KigyoCd
AND 買掛締年月日 >= @varSeisanDate

IF @strKaikake<>'' 
	RETURN '9' + REPLACE(@strKaikake,'/','')

/*■ M_発注ｺﾝﾄﾛｰﾙよりｿﾌﾒﾘ対象かどうかのﾌﾗｸﾞを取得(M_発注ｺﾝﾄﾛｰﾙが無い場合は0をセット) */
IF @KigyoCd <> 0
BEGIN
SET @numChkCd = NULL
	SELECT 
		@numChkCd = 企業CD
		,@intSoftomFlg = ｿﾌﾒﾘ使用ﾌﾗｸﾞ
		,@intUsingDayFlg = 使用日利用区分
		,@intKowakeNyuryokuRiyouFlg = 小分け入力利用区分
	FROM 
		M_発注ｺﾝﾄﾛｰﾙ 
	WHERE 
		企業CD = @KigyoCd
	
	IF @numChkCd IS NULL 
	BEGIN
		SET @intSoftomFlg = 0
		SET @intUsingDayFlg = 0
		SET @intKowakeNyuryokuRiyouFlg = 0
	END

END

/* ■M_在庫ｺﾝﾄﾛｰﾙが存在するか？ */
SET @intZaikoFlg = 0
SELECT 
	 @intZaikoFlg = COUNT(企業CD)
	,@ShimeNengetsu = 締年月
	,@vcrKeihiKeijoKbn = 経費科目在庫計上区分
	,@vcrTankaKbnS = 単価計算区分2
FROM 
	M_在庫ｺﾝﾄﾛｰﾙ
WHERE 
	企業CD = @KigyoCd
GROUP BY 締年月, 経費科目在庫計上区分, 単価計算区分2

/* M_在庫ｺﾝﾄﾛｰﾙが存在する企業のみ在庫締Fﾁｪｯｸを行う */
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


/* SYSTEM日付取得 */
SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

SET @vcrDate_Prev = ''

	BEGIN TRANSACTION	/* トランザクション */

/* M_在庫ｺﾝﾄﾛｰﾙが存在する企業のみ在庫調整(削除)を行う */
IF @intZaikoFlg = 1
BEGIN
	/* 在庫調整(削除) */
	DECLARE csrKoushinSyokuzai CURSOR FOR 
	SELECT
		 S_仕入伝票HF.企業CD
		,S_仕入伝票HF.店舗CD
		,S_仕入伝票HF.部門CD
		,S_仕入伝票MF.企業食材CD
		,仕入数量
		,店舗仕入金額
		,仕入金額
		,S_仕入伝票HF.精算仕入日
		,S_仕入伝票HF.伝票区分
		,M_科目.経費区分
	FROM
		S_仕入伝票MF
	INNER JOIN
		S_仕入伝票HF
	ON
		S_仕入伝票MF.企業CD = S_仕入伝票HF.企業CD
	AND S_仕入伝票MF.企業伝票番号 = S_仕入伝票HF.企業伝票番号
	LEFT JOIN
		M_科目
	ON
		S_仕入伝票HF.企業CD=M_科目.企業CD
	AND S_仕入伝票HF.科目CD=M_科目.科目CD
	WHERE
		S_仕入伝票HF.企業CD = @KigyoCd
	AND S_仕入伝票HF.企業伝票番号 IN (@KigyoDenpyoNo)
	ORDER BY
		 S_仕入伝票HF.企業CD
		,S_仕入伝票HF.店舗CD
		,S_仕入伝票HF.部門CD
		,S_仕入伝票HF.精算仕入日
		,S_仕入伝票MF.企業食材CD
	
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
			   @vcrKeihiKbn
	
	/* 対象食材がある場合のみ処理 */
	IF @@FETCH_STATUS <> -1 
	BEGIN
		/* 精算仕入日(在庫調整(削除)時)の保持 */
		SET @vcrDate_Prev = @vcrDate
		
		/* 取得件数分繰り返す */
		WHILE @@FETCH_STATUS <> -1
		BEGIN
			/* 返品伝票については、仕入数量・店舗仕入金額・仕入金額の符号を逆転させる */
			IF @vcrKbn = 1
			BEGIN
				SET @vcrSu = -1 * @vcrSu
				SET @vcrTenpoKin = -1 * @vcrTenpoKin
				SET @vcrHonbuKin = -1 * @vcrHonbuKin
			END
			
			/* 経費区分在庫計上区分=0（計上しない）の場合、経費科目は数量・金額を更新しない */
			IF @vcrKeihiKeijoKbn = 0 and @vcrKeihiKbn = 1
			BEGIN
				SET @vcrSu = 0
				SET @vcrTenpoKin = 0
				SET @vcrHonbuKin = 0
			END
			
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
			AND 年月日 BETWEEN @vcrGetsudo_From AND @vcrGetsudo_To
			
			/* 対象月判定 */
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
			
			/* 在庫F更新（今回登録金額を差し引く） */
			UPDATE G_在庫F SET
				当月仕入入庫数		 = 当月仕入入庫数		 - CASE WHEN @TsukiKbn = 0 THEN @vcrSu ELSE 0 END,
				当月仕入入庫金額	 = 当月仕入入庫金額		 - CASE WHEN @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END,
				当月本部仕入入庫金額 = 当月本部仕入入庫金額	 - CASE WHEN @TsukiKbn = 0 THEN @vcrHonbuKin ELSE 0 END,
				翌月仕入入庫数		 = 翌月仕入入庫数		 - CASE WHEN @TsukiKbn = 1 THEN @vcrSu ELSE 0 END,
				翌月仕入入庫金額	 = 翌月仕入入庫金額		 - CASE WHEN @TsukiKbn = 1 THEN @vcrTenpoKin ELSE 0 END,
				翌月本部仕入入庫金額 = 翌月本部仕入入庫金額	 - CASE WHEN @TsukiKbn = 1 THEN @vcrHonbuKin ELSE 0 END,
				現在庫数			 = 現在庫数				 - CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrSu ELSE 0 END, 
				現在庫金額			 = 現在庫金額			 - CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrTenpoKin ELSE 0 END, 
				当月棚卸出庫数		 = 当月棚卸出庫数		 - CASE WHEN @vcrDate <= @vcrDateTana AND @TsukiKbn = 0 THEN @vcrSu ELSE 0 END,
				当月棚卸出庫金額	 = 当月棚卸出庫金額		 - CASE WHEN @vcrDate <= @vcrDateTana AND @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END,
				翌月棚卸出庫数		 = 翌月棚卸出庫数		 - CASE WHEN @vcrDate <= @vcrDateTana_Saishin AND ((@TsukiKbn = 1) OR (@TsukiKbn = 0 AND '0000/00/00' = @vcrDateTana))
															   THEN @vcrSu
															   ELSE 0
															   END,
				翌月棚卸出庫金額	 = 翌月棚卸出庫金額		 - CASE WHEN @vcrDate <= @vcrDateTana_Saishin AND ((@TsukiKbn = 1) OR (@TsukiKbn = 0 AND '0000/00/00' = @vcrDateTana))
															   THEN @vcrTenpoKin
															   ELSE 0
															   END,
				ﾕｰｻﾞID = @UserID,
				更新日付 = @varSysDate
			WHERE
				企業CD = @vcrKigyo
			AND 店舗CD = @vcrTenpo
			AND 部門CD = @vcrBumon
			AND 企業食材CD = @vcrSyokuzaiCd
			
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
					   @vcrKeihiKbn
		END
	END
	
	/* カーソルを閉じる */
	Close csrKoushinSyokuzai
	
	/* カーソルを削除 */
	DEALLOCATE csrKoushinSyokuzai
END
/* M_在庫ｺﾝﾄﾛｰﾙが存在する企業のみ在庫調整(削除)を行う ココマデ */


/* 更新フラグ判定 */
IF @intTuikaKbn=3
BEGIN
	SET @intKoshinKbn = 9
	SET @intTuikaKbn = 2 
END
ELSE IF @intTuikaKbn=2
	SET @intKoshinKbn = 1
ELSE
	SET @intKoshinKbn = 0


/* S_仕入伝票HF登録・更新 */
IF @intTuikaKbn=1 or @intTuikaKbn=2
BEGIN
	/* 追加(仕入伝票登録) */
	
	/* 入出荷予定伝票用追加区分をセット(新規) */
	SET @intTuikaKbn_NyuShukkaYotei = 0
	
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
		SELECT
			@numEigyoCd = 営業所CD
		FROM
			M_仕入先営業所設定
		WHERE
			企業CD = @KigyoCd
		AND 仕入先CD = @numShiireCd
		AND 店舗CD = @numTenpoCd
		IF @numEigyoCd IS NULL 
			SET @numEigyoCd = 0
	END
	
	/* S_仕入伝票HFへの登録 */
	SET @intError = 54				/* 実行番号のｾｯﾄ*/
	INSERT INTO S_仕入伝票HF 
	(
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
		更新日付
	)
	VALUES
	(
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
		@varSysDate
	)
	IF @@error <> 0 GOTO Error_RollBack
	
	/* S_仕入伝票ｻﾌﾞHF作成処理 */
	INSERT INTO S_仕入伝票ｻﾌﾞHF 
	(
		企業CD,
		企業伝票番号,
		配送ﾊﾟﾀｰﾝCD,
		消費税率,
		伝票内税消費税金額,
		店舗伝票内税消費税金額,
		ﾕｰｻﾞID,
		更新日付
	)
	VALUES
	(
		@KigyoCd,
		@KigyoDenpyoNo,
		@monHaisouPattern,
		@monSyouhizeiritu,
		@numUtizeiSyouhizei,
		@numTenpoUtizeiSyouhizei,
		@UserID,
		@varSysDate
	)
	IF @@error <> 0 GOTO Error_RollBack
END
ELSE
BEGIN
	/*更新(仕入伝票訂正)*/
	
	/* 入出荷予定伝票用追加区分をセット(更新) */
	SET @intTuikaKbn_NyuShukkaYotei = 1
	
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
	
	/* S_仕入伝票HFの更新 */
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
		WHERE
			企業CD = @KigyoCd
		AND 企業伝票番号 = @KigyoDenpyoNo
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
		WHERE
			企業CD = @KigyoCd
		AND 企業伝票番号 = @KigyoDenpyoNo
	END
	IF @@error <> 0 GOTO Error_RollBack
	
	/* S_仕入伝票ｻﾌﾞHF存在ﾁｪｯｸ */
	SET @numChkCd = NULL
	SELECT 
		@numChkCd = 企業CD 
	FROM 
		S_仕入伝票ｻﾌﾞHF
	WHERE 
		企業CD = @KigyoCd
	AND 企業伝票番号 = @KigyoDenpyoNo
	
	IF @numChkCd IS NULL
	BEGIN
		/* S_仕入伝票ｻﾌﾞHFが存在しない場合、S_仕入伝票ｻﾌﾞHFへ登録 */
		INSERT INTO S_仕入伝票ｻﾌﾞHF
		(
			企業CD,
			企業伝票番号,
			配送ﾊﾟﾀｰﾝCD,
			消費税率,
			伝票内税消費税金額,
			店舗伝票内税消費税金額,
			ﾕｰｻﾞID,
			更新日付
		)
		VALUES
		(
			@KigyoCd,
			@KigyoDenpyoNo,
			@monHaisouPattern,
			@monSyouhizeiritu,
			@numUtizeiSyouhizei,
			@numTenpoUtizeiSyouhizei,
			@UserID,
			@varSysDate
		)
	END
	ELSE
	BEGIN
		/* S_仕入伝票ｻﾌﾞHFが存在する場合、S_仕入伝票ｻﾌﾞHFを更新 */
		UPDATE S_仕入伝票ｻﾌﾞHF SET 
			配送ﾊﾟﾀｰﾝCD = @monHaisouPattern,
			消費税率 = @monSyouhizeiritu,
			伝票内税消費税金額 = @numUtizeiSyouhizei,
			店舗伝票内税消費税金額 = @numTenpoUtizeiSyouhizei,
			ﾕｰｻﾞID = @UserID,
			更新日付 = @varSysDate
		WHERE
			企業CD = @KigyoCd
		AND 企業伝票番号 = @KigyoDenpyoNo
	END
END
/* S_仕入伝票HF登録・更新 ココマデ */


/* S_仕入伝票MF登録・更新 */
SET @intLoopCnt=0
SET @intunCnt=0

WHILE @intLoopCnt<6
BEGIN
	/* ソフメリ対象または使用日利用かどうかで項目数が変わってくる */
	IF @intSoftomFlg = 1 OR @intUsingDayFlg <> 0 OR @intKowakeNyuryokuRiyouFlg <>0
		SET @intStartNo = @intLoopCnt * 192 + 1
	ELSE
		SET @intStartNo = @intLoopCnt * 70 + 1

	SET @intStartNo2 = @intLoopCnt * 32 + 1
	SET @intStartNo3 = @intLoopCnt * 60 + 1
	
	/* S_仕入伝票MF用変数SET */
	SET @intTuikaKbn			= CONVERT(int,SUBSTRING(@DenpyoKingakuM,@intStartNo2,1))				/* 追加ﾌﾗｸﾞ */
	SET @numRowNo				= CONVERT(int,SUBSTRING(@DenpyoKingakuM,@intStartNo2+1,2))-@intunCnt	/* 行番号 */
	SET @numKigyoSyokuzaiCd		= REPLACE(SUBSTRING(@DenpyoDataM,@intStartNo,13),' ','')				/* 企業食材CD */
	SET @numGyotaiSyokuzaiCd	= REPLACE(SUBSTRING(@DenpyoDataM,@intStartNo+13,13),' ','')				/* 業者食材CD */
	SET @numHattyuSu			= CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+26,11))/1000		/* 発注数量 */
	SET @numSyukkaSu			= CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+37,11))/1000		/* 出荷数量 */
	SET @numTanka				= CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+48,9))/100			/* 単価 */
	SET @numTenpoTanka			= CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+57,9))/100			/* 店舗単価 */	
	SET @intTekiyoCd			= CONVERT(int,SUBSTRING(@DenpyoDataM,@intStartNo+66,4))					/* 摘要CD */

	/* S_仕入伝票ｻﾌﾞMF用変数SET */
	IF @intSoftomFlg = 1 OR @intUsingDayFlg <> 0 OR @intKowakeNyuryokuRiyouFlg <>0
	BEGIN
		SET @numHacchushoKenNohinshoNo  = CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+70,12))    /* 発注書兼納品書No */
		SET @varJisshiDate              = SUBSTRING(@DenpyoDataM,@intStartNo+82,10)						/* 実施日 */
		SET @numTeikyoTimeCode          = CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+92,8))		/* 提供時間CD */     
		SET @varShokusyuName            = REPLACE(SUBSTRING(@DenpyoDataM,@intStartNo+100,30),' ','')	/* 食種名 */    
		SET @varRyoriName               = REPLACE(SUBSTRING(@DenpyoDataM,@intStartNo+130,60),' ','')	/* 料理名 */
		SET @numKowakeRecNum            = CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+190,2))	/* 小分け行番号 */
	END

	SET @numShiireSu			= CONVERT(numeric,SUBSTRING(@DenpyoKingakuM,@intStartNo2+3,11))/1000	/* 仕入数量 */
	SET @intKingaku				= CONVERT(numeric,SUBSTRING(@DenpyoKingakuM,@intStartNo2+14,9))			/* 金額 */
	SET @intTenpoKingaku		= CONVERT(numeric,SUBSTRING(@DenpyoKingakuM,@intStartNo2+23,9))			/* 店舗金額 */
	SET @varTekiyoMongon		= REPLACE(CONVERT(varchar(60),SUBSTRING(CONVERT(TEXT,@DenpyoTekiyoM),@intStartNo3,60)),' ','')	/* 摘要文言 */
	SET @varSysDate				= REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')						/* SYSTEM日付取得 */
	
	IF @intTuikaKbn=9 BREAK		/*データがない場合*/
	
	IF @intTuikaKbn=1 OR @intTuikaKbn=2
		BEGIN
			SET @intError = 64			/* 実行番号のｾｯﾄ*/
			INSERT INTO S_仕入伝票MF 
			(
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
				更新日付
			)
			VALUES
			(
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
				@varSysDate
			)
				IF @@error <> 0 GOTO Error_RollBack

			/* S_仕入伝票MFｻﾌﾞ登録 */
			/* (ソフメリ対象企業または使用日利用または小分け入力利用の場合) */
			IF @intSoftomFlg = 1 OR @intUsingDayFlg <> 0 OR @intKowakeNyuryokuRiyouFlg <>0
			BEGIN
				SET @intError = 104			/* 実行番号のｾｯﾄ*/
				INSERT INTO S_仕入伝票ｻﾌﾞMF 
				(
					  企業CD
					, 企業伝票番号
					, 行番号
					, 発注書兼納品書番号
					, 実施日
					, 食種名
					, 提供時間CD
					, 料理名
					, 発注者
					, 責任者
					, 小分け行番号
					, ﾕｰｻﾞID
					, 更新日付
				)
				VALUES
				(
					@KigyoCd,
					@KigyoDenpyoNo,
					@numRowNo,
					@numHacchushoKenNohinshoNo,
					@varJisshiDate,
					@varShokusyuName,
					@numTeikyoTimeCode,
					@varRyoriName,
					'',
					'',
					@numKowakeRecNum,
					@UserID,
					@varSysDate
				)
					IF @@error <> 0 GOTO Error_RollBack
			END
		END
	ELSE
	/* 更新 */
	BEGIN
		SET @intError = 65			/* 実行番号のｾｯﾄ*/
		UPDATE S_仕入伝票MF SET 
			仕入数量 = @numShiireSu,
			店舗仕入単価 = @numTenpoTanka,
			店舗仕入金額 = @intTenpoKingaku,
			仕入単価 = @numTanka,
			仕入金額 = @intKingaku,
			ﾕｰｻﾞID = @UserID,
			更新日付 = @varSysDate
		WHERE
			企業CD = @KigyoCd
		AND 企業伝票番号 = @KigyoDenpyoNo
		AND 行番号 = @numRowNo
			
		IF @@error <> 0 GOTO Error_RollBack

		/* (使用日利用または小分け入力利用の場合) */
		IF @intUsingDayFlg <> 0 OR @intKowakeNyuryokuRiyouFlg <>0
		BEGIN
			/*S_仕入伝票ｻﾌﾞMF存在チェック*/
			SET @numChkCd = NULL
		
			SELECT 
				@numChkCd = 企業CD 
			FROM 
				S_仕入伝票ｻﾌﾞMF
			WHERE 
				企業CD = @KigyoCd
			AND 企業伝票番号 = @KigyoDenpyoNo
			AND 行番号 = @numRowNo

			SET @intError = 105			/* 実行番号のｾｯﾄ*/
			IF @numChkCd IS NULL 								
			BEGIN
				INSERT INTO S_仕入伝票ｻﾌﾞMF 
				(
					企業CD
					, 企業伝票番号
					, 行番号
					, 発注書兼納品書番号
					, 実施日
					, 食種名
					, 提供時間CD
					, 料理名
					, 発注者
					, 責任者
					, 小分け行番号
					, ﾕｰｻﾞID
					, 更新日付
				)
				VALUES
				(
					@KigyoCd,
					@KigyoDenpyoNo,
					@numRowNo,
					@numHacchushoKenNohinshoNo,
					@varJisshiDate,
					@varShokusyuName,
					@numTeikyoTimeCode,
					@varRyoriName,
					'',
					'',
					@numKowakeRecNum,
					@UserID,
					@varSysDate
				)
				IF @@error <> 0 GOTO Error_RollBack
			END
			ELSE
			BEGIN
				/* (使用日利用の場合) */
				IF @intUsingDayFlg <> 0
				BEGIN
					UPDATE S_仕入伝票ｻﾌﾞMF SET 
						実施日 = @varJisshiDate,
						ﾕｰｻﾞID = @UserID,
						更新日付 = @varSysDate
					WHERE
						企業CD = @KigyoCd
					AND 企業伝票番号 = @KigyoDenpyoNo
					AND 行番号 = @numRowNo		

				IF @@error <> 0 GOTO Error_RollBack	
				END
			END
		END
	END

	SET @intLoopCnt=@intLoopCnt+1	/* ﾙｰﾌﾟｶｳﾝﾄ */
END
/* S_仕入伝票MF登録・更新 ココマデ */


/* S_入出荷予定伝票HF、MF登録・更新 */
/* S_入出荷予定伝票存在ﾁｪｯｸ */
SET @numChkCd = NULL
SET @intLoopCnt=0
SET @intunCnt=0

SELECT 
	@numChkCd = 企業CD, 
	@intSyukkaFlg = 出荷確定ﾌﾗｸﾞ 
FROM 
	S_入出荷予定伝票HF
WHERE 
	企業CD = @KigyoCd
AND 企業伝票番号 = @KigyoDenpyoNo

IF @numChkCd IS NULL
BEGIN
	IF @intTuikaKbn_NyuShukkaYotei = 0
	BEGIN
		 /*S_入出荷予定伝票HF存在しない かつ 新規伝票登録時*/
		 /*（伝票訂正時はS_入出荷予定伝票HF存在しなくてもINSERTしない）*/
		WHILE @intLoopCnt<6
		BEGIN
			IF @intSoftomFlg = 1 OR @intUsingDayFlg <> 0 OR @intKowakeNyuryokuRiyouFlg <>0
				SET @intStartNo = @intLoopCnt * 192 + 1
			ELSE
				SET @intStartNo = @intLoopCnt * 70 + 1

			SET @intStartNo2 = @intLoopCnt * 32 + 1
			SET @intStartNo3 = @intLoopCnt * 60 + 1
			
			/* S_仕入伝票MF用変数SET */
			SET @intTuikaKbn			= CONVERT(int,SUBSTRING(@DenpyoKingakuM,@intStartNo2,1))				/* 追加ﾌﾗｸﾞ */			
			SET @numRowNo				= CONVERT(int,SUBSTRING(@DenpyoKingakuM,@intStartNo2+1,2))-@intunCnt	/* 行番号 */
			SET @numKigyoSyokuzaiCd		= REPLACE(SUBSTRING(@DenpyoDataM,@intStartNo,13),' ','')				/* 企業食材CD */
			SET @numGyotaiSyokuzaiCd	= REPLACE(SUBSTRING(@DenpyoDataM,@intStartNo+13,13),' ','')				/* 業者食材CD */
			SET @numHattyuSu			= CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+26,11))/1000		/* 発注数量 */
			SET @numSyukkaSu			= CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+37,11))/1000		/* 出荷数量 */
			SET @numTanka				= CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+48,9))/100			/* 単価 */
			SET @numTenpoTanka			= CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+57,9))/100			/* 店舗単価 */
			SET @intTekiyoCd			= CONVERT(int,SUBSTRING(@DenpyoDataM,@intStartNo+66,4))					/* 摘要CD */
			SET @numShiireSu			= CONVERT(numeric,SUBSTRING(@DenpyoKingakuM,@intStartNo2+3,11))/1000	/* 仕入数量 */
			SET @intKingaku				= CONVERT(numeric,SUBSTRING(@DenpyoKingakuM,@intStartNo2+14,9))			/* 金額 */
			SET @intTenpoKingaku		= CONVERT(numeric,SUBSTRING(@DenpyoKingakuM,@intStartNo2+23,9))			/* 店舗金額 */
			SET @varTekiyoMongon		= REPLACE(CONVERT(varchar(60),SUBSTRING(CONVERT(TEXT,@DenpyoTekiyoM),@intStartNo3,60)),' ','')	/* 摘要文言 */
			/* S_入出荷予定伝票ｻﾌﾞMF用変数SET */
			IF @intSoftomFlg = 1 OR @intUsingDayFlg <> 0 OR @intKowakeNyuryokuRiyouFlg <>0
			BEGIN
				SET @numHacchushoKenNohinshoNo  = CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+70,12))    /* 発注書兼納品書No */
				SET @varJisshiDate              = SUBSTRING(@DenpyoDataM,@intStartNo+82,10)						/* 実施日 */
				SET @numTeikyoTimeCode          = CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+92,8))		/* 提供時間CD */     
				SET @varShokusyuName            = REPLACE(SUBSTRING(@DenpyoDataM,@intStartNo+100,30),' ','')	/* 食種名 */    
				SET @varRyoriName               = REPLACE(SUBSTRING(@DenpyoDataM,@intStartNo+130,60),' ','')	/* 料理名 */
				SET @numKowakeRecNum            = CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+190,2))	/* 小分け行番号 */
			END
			SET @varSysDate				= REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')						/* SYSTEM日付取得 */
			
			IF @intTuikaKbn=9 BREAK		/*データがない場合*/
			
			/*S_入出荷予定伝票MF
			  ※出荷数量をもとに未出荷一覧では出荷確定処理が行われるため、
			    出荷数量に仕入数量と同じ値をセット*/
			
			SET @intError = 84			/* 実行番号のｾｯﾄ*/
			INSERT INTO S_入出荷予定伝票MF 
			(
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
				更新日付
			)
			VALUES
			(
				@KigyoCd,
				@KigyoDenpyoNo,
				@numRowNo,
				@numKigyoSyokuzaiCd,
				@numGyotaiSyokuzaiCd,
				@numHattyuSu,
				@numShiireSu,
				@numShiireSu,
				@numTenpoTanka,
				@intTenpoKingaku,
				@numTanka,
				@intKingaku,
				@intTekiyoCd,
				@varTekiyoMongon,
				@UserID,
				@varSysDate
			)
			IF @@error <> 0 GOTO Error_RollBack

			/* (ソフメリ対象企業または使用日利用または小分け入力利用の場合) */
			IF @intSoftomFlg = 1  OR @intUsingDayFlg <> 0 OR @intKowakeNyuryokuRiyouFlg <>0
			BEGIN	
				SET @intError = 114			/* 実行番号のｾｯﾄ*/
				INSERT INTO S_入出荷予定伝票ｻﾌﾞMF 
				(
					  企業CD
					, 企業伝票番号
					, 行番号
					, 発注書兼納品書番号
					, 実施日
					, 食種名
					, 提供時間CD
					, 料理名
					, 発注者
					, 責任者
					, 小分け行番号
					, ﾕｰｻﾞID
					, 更新日付
				)
				VALUES
				(
					@KigyoCd,
					@KigyoDenpyoNo,
					@numRowNo,
					@numHacchushoKenNohinshoNo,
					@varJisshiDate,
					@varShokusyuName,
					@numTeikyoTimeCode,
					@varRyoriName,
					'',
					'',
					@numKowakeRecNum,
					@UserID,
					@varSysDate
				)
				IF @@error <> 0 GOTO Error_RollBack
			END
			
			SET @intLoopCnt=@intLoopCnt+1	/* ﾙｰﾌﾟｶｳﾝﾄ */
		END
		
		/*S_入出荷予定伝票HF作成処理*/
		SET @intError = 74			/* 実行番号のｾｯﾄ*/
		INSERT INTO S_入出荷予定伝票HF
		(
			企業CD,
			企業伝票番号,
			元企業伝票番号,
			仕入先伝票番号,
			店舗CD,
			部門CD,
			仕入先CD,
			仕入先営業所CD,
			科目CD,
			発注日,
			仕入日,
			精算仕入日,
			検品区分,
			伝票区分,
			支払区分,
			出荷確定ﾌﾗｸﾞ,
			出荷修正ﾌﾗｸﾞ,
			明細件数,
			検品ﾌﾗｸﾞ,
			店舗伝票合計金額,
			店舗伝票外税対象金額,
			店舗伝票外税消費税金額,
			伝票合計金額,
			伝票外税対象金額,
			伝票外税消費税金額,
			検品日時,
			伝票発行区分,
			更新ﾌﾗｸﾞ,
			ﾕｰｻﾞID,
			更新日付
		)
		VALUES
		(
			@KigyoCd,
			@KigyoDenpyoNo,
			@numMotoKigyoDenpyoNo,
			@numShiireDenpyoNo,
			@numTenpoCd,
			@numBumonCd,
			@numShiireCd,
			@numEigyoCd,
			@numKamokuCd,
			@varHattyuDate,
			@varShiireDate,
			@varSeisanDate,
			@intKenpinKbn,
			@intDenpyoKbn,
			@intShiharaiKbn,
			0,
			0,
			@intLoopCnt,
			1,
			@numTenpoTotalKingaku,
			@numTenpoSotozeiTaisyo,
			@numTenpoSyohizei,
			@numTotalKingaku,
			@numSotozeiTaisyo,
			@numSyohizei,
			@varSysDate,
			0,
			@intKoshinKbn,
			@UserID,
			@varSysDate
		)
		IF @@error <> 0 GOTO Error_RollBack
		
		/*S_入出荷予定伝票ｻﾌﾞ作成処理*/
		SET @intError = 94			/* 実行番号のｾｯﾄ*/
		INSERT INTO S_入出荷予定伝票ｻﾌﾞHF 
		(
			企業CD,
			企業伝票番号,
			配送ﾊﾟﾀｰﾝCD,
			消費税率,
			ﾋﾟｯｷﾝｸﾞ日,
			伝票内税消費税金額,
			店舗伝票内税消費税金額,
			ﾕｰｻﾞID,
			更新日付
		)
		VALUES
		(
			@KigyoCd,
			@KigyoDenpyoNo,
			@monHaisouPattern,
			@monSyouhizeiritu,
			'',
			@numUtizeiSyouhizei,
			@numTenpoUtizeiSyouhizei,
			@UserID,
			@varSysDate
		)
		IF @@error <> 0 GOTO Error_RollBack
	END
END
ELSE
BEGIN
	/*入出荷予定伝票が存在する*/
	/* 入荷予定伝票更新 */
	SET @intError = 75				/* 実行番号のｾｯﾄ*/
	UPDATE S_入出荷予定伝票HF SET
		検品ﾌﾗｸﾞ = 1,
		検品日時 = @varSysDate,
		ﾕｰｻﾞID = @UserID
	WHERE
		企業CD = @KigyoCd
	AND 企業伝票番号 = @KigyoDenpyoNo
	
	IF @@error <> 0 GOTO Error_RollBack
	
	IF @intSyukkaFlg = 0  /*出荷確定ﾌﾗｸ(未出荷の間)*/
	BEGIN
		/* S_入荷予定伝票MF更新 */
		SET @numChkCd = NULL
		SET @intLoopCnt=0
		SET @intunCnt=0
		
		WHILE @intLoopCnt<6
		BEGIN
			IF @intSoftomFlg = 1 OR @intUsingDayFlg <> 0 OR @intKowakeNyuryokuRiyouFlg <>0
				SET @intStartNo = @intLoopCnt * 192 + 1
			ELSE
				SET @intStartNo = @intLoopCnt * 70 + 1

			SET @intStartNo2 = @intLoopCnt * 32 + 1
	        SET @intStartNo3 = @intLoopCnt * 60 + 1
	        
			/* S_仕入伝票MF用変数SET */
			SET @intTuikaKbn		= CONVERT(int,SUBSTRING(@DenpyoKingakuM,@intStartNo2,1))				/* 追加ﾌﾗｸﾞ */
			SET @numRowNo			= CONVERT(int,SUBSTRING(@DenpyoKingakuM,@intStartNo2+1,2))-@intunCnt	/* 行番号 */
			SET @numHattyuSu		= CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+26,11))/1000		/* 発注数量 */
			SET @numSyukkaSu		= CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+37,11))/1000		/* 出荷数量 */
			SET @numTanka			= CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+48,9))/100			/* 単価 */
			SET @numTenpoTanka		= CONVERT(numeric,SUBSTRING(@DenpyoDataM,@intStartNo+57,9))/100			/* 店舗単価 */			
			SET @intTekiyoCd		= CONVERT(int,SUBSTRING(@DenpyoDataM,@intStartNo+66,4))					/* 摘要CD */
			SET @numShiireSu		= CONVERT(numeric,SUBSTRING(@DenpyoKingakuM,@intStartNo2+3,11))/1000	/* 仕入数量 */
			SET @intKingaku			= CONVERT(numeric,SUBSTRING(@DenpyoKingakuM,@intStartNo2+14,9))			/* 金額 */
			SET @intTenpoKingaku	= CONVERT(numeric,SUBSTRING(@DenpyoKingakuM,@intStartNo2+23,9))			/* 店舗金額 */
			SET @varSysDate			= REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')						/* SYSTEM日付取得 */
			
			IF @intTuikaKbn=9 BREAK		/*データがない場合*/
			
			/*S_入出荷予定伝票MF*/
			SET @intError = 85			/* 実行番号のｾｯﾄ*/
			UPDATE S_入出荷予定伝票MF SET 
				仕入数量 = @numShiireSu,
				店舗仕入単価 = @numTenpoTanka,
				店舗仕入金額 = @intTenpoKingaku,
				仕入単価 = @numTanka,
				仕入金額 = @intKingaku,
				ﾕｰｻﾞID = @UserID,
				更新日付 = @varSysDate
			WHERE
				企業CD = @KigyoCd
			AND 企業伝票番号 = @KigyoDenpyoNo
			AND 行番号 = @numRowNo
			
			IF @@error <> 0 GOTO Error_RollBack
			

			/* (使用日利用または小分け入力利用の場合) */
			IF @intUsingDayFlg <> 0 OR @intKowakeNyuryokuRiyouFlg <>0
			BEGIN
				/*S_入出荷予定伝票ｻﾌﾞMF存在チェック*/
				SET @numChkCd = NULL
		
				SELECT 
					@numChkCd = 企業CD 
				FROM 
					S_入出荷予定伝票ｻﾌﾞMF
				WHERE 
					企業CD = @KigyoCd
				AND 企業伝票番号 = @KigyoDenpyoNo
				AND 行番号 = @numRowNo

				SET @intError = 105			/* 実行番号のｾｯﾄ*/
				IF @numChkCd IS NULL 				
				BEGIN
					INSERT INTO S_入出荷予定伝票ｻﾌﾞMF 
					(
						企業CD
						, 企業伝票番号
						, 行番号
						, 検品ﾁｪｯｸﾌﾗｸﾞ
						, 発注書兼納品書番号
						, 実施日
						, 食種名
						, 提供時間CD
						, 料理名
						, 発注者
						, 責任者
						, 小分け行番号
						, ﾕｰｻﾞID
						, 更新日付
					)
					VALUES
					(
						@KigyoCd,
						@KigyoDenpyoNo,
						@numRowNo,
						0,
						@numHacchushoKenNohinshoNo,
						@varJisshiDate,
						@varShokusyuName,
						@numTeikyoTimeCode,
						@varRyoriName,
						'',
						'',
						@numKowakeRecNum,
						@UserID,
						@varSysDate
					)
					IF @@error <> 0 GOTO Error_RollBack
				END
				ELSE
				BEGIN
					/* (使用日利用の場合) */
					IF @intUsingDayFlg <> 0
						UPDATE S_入出荷予定伝票ｻﾌﾞMF SET 
							実施日 = @varJisshiDate,
							ﾕｰｻﾞID = @UserID,
							更新日付 = @varSysDate
						WHERE
							企業CD = @KigyoCd
						AND 企業伝票番号 = @KigyoDenpyoNo
						AND 行番号 = @numRowNo

					IF @@error <> 0 GOTO Error_RollBack
				END
			END
			SET @intLoopCnt=@intLoopCnt+1	/* ﾙｰﾌﾟｶｳﾝﾄ */
		END
		
		/* S_入荷予定伝票HF更新 */
		SET @intError = 75				/* 実行番号のｾｯﾄ*/
		UPDATE S_入出荷予定伝票HF SET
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
		WHERE
			企業CD = @KigyoCd
		AND 企業伝票番号 = @KigyoDenpyoNo
		
		IF @@error <> 0 GOTO Error_RollBack
		
		/*S_入出荷予定伝票ｻﾌﾞHF存在チェック*/
		SET @numChkCd = NULL
		
		SELECT 
			@numChkCd = 企業CD 
		FROM 
			S_入出荷予定伝票ｻﾌﾞHF
		WHERE 
			企業CD = @KigyoCd
		AND 企業伝票番号 = @KigyoDenpyoNo
		
		IF @numChkCd IS NULL 
		BEGIN
			/*S_入出荷予定伝票ｻﾌﾞ作成*/
			SET @intError = 94			/* 実行番号のｾｯﾄ*/
			INSERT INTO S_入出荷予定伝票ｻﾌﾞHF 
			(
				企業CD,
				企業伝票番号,
				配送ﾊﾟﾀｰﾝCD,
				消費税率,
				ﾋﾟｯｷﾝｸﾞ日,
				伝票内税消費税金額,
				店舗伝票内税消費税金額,
				ﾕｰｻﾞID,
				更新日付
			)
			VALUES
			(
				@KigyoCd,
				@KigyoDenpyoNo,
				@monHaisouPattern,
				@monSyouhizeiritu,
				'',
				@numUtizeiSyouhizei,
				@numTenpoUtizeiSyouhizei,
				@UserID,
				@varSysDate
			)
			IF @@error <> 0 GOTO Error_RollBack
		END
		ELSE
		BEGIN
			/*S_入出荷予定伝票ｻﾌﾞ更新*/
			SET @intError = 95			/* 実行番号のｾｯﾄ*/
			UPDATE S_入出荷予定伝票ｻﾌﾞHF SET 
				配送ﾊﾟﾀｰﾝCD = @monHaisouPattern,
				消費税率 = @monSyouhizeiritu,
				伝票内税消費税金額 = @numUtizeiSyouhizei,
				店舗伝票内税消費税金額 = @numTenpoUtizeiSyouhizei,
				ﾕｰｻﾞID = @UserID,
				更新日付 = @varSysDate
			WHERE
				企業CD = @KigyoCd
			AND 企業伝票番号 = @KigyoDenpyoNo
			
			IF @@error <> 0 GOTO Error_RollBack
		END
	END
END
/* S_入出荷予定伝票HF、MF登録・更新 ココマデ */


/* M_在庫ｺﾝﾄﾛｰﾙが存在する企業のみ在庫調整(追加)を行う */
IF @intZaikoFlg = 1
BEGIN
	/* 在庫調整(追加) */
	DECLARE csrKoushinSyokuzai CURSOR FOR 
	SELECT
		 S_仕入伝票HF.企業CD
		,S_仕入伝票HF.店舗CD
		,S_仕入伝票HF.部門CD
		,S_仕入伝票MF.企業食材CD
		,仕入数量
		,店舗仕入金額
		,仕入金額
		,S_仕入伝票MF.店舗仕入単価
		,S_仕入伝票MF.仕入単価
		,S_仕入伝票HF.精算仕入日
		,S_仕入伝票HF.伝票区分
		,M_科目.経費区分
	FROM
		S_仕入伝票MF 
	INNER JOIN
		S_仕入伝票HF
	ON
		S_仕入伝票MF.企業CD = S_仕入伝票HF.企業CD
	AND S_仕入伝票MF.企業伝票番号 = S_仕入伝票HF.企業伝票番号
	LEFT JOIN
		M_在庫ｺﾝﾄﾛｰﾙ
	ON
		S_仕入伝票HF.企業CD=M_在庫ｺﾝﾄﾛｰﾙ.企業CD
	LEFT JOIN
		M_科目
	ON
		S_仕入伝票HF.企業CD=M_科目.企業CD
	AND S_仕入伝票HF.科目CD=M_科目.科目CD
	WHERE
		S_仕入伝票HF.企業CD = @KigyoCd
	AND S_仕入伝票HF.企業伝票番号 IN (@KigyoDenpyoNo)
	ORDER BY
		 S_仕入伝票HF.企業CD
		,S_仕入伝票HF.店舗CD
		,S_仕入伝票HF.部門CD
		,S_仕入伝票HF.精算仕入日
		,S_仕入伝票MF.企業食材CD
	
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
			   @vcrKeihiKbn
	
	/* 対象食材がある場合のみ処理 */
	IF @@FETCH_STATUS <> -1 
	BEGIN
		/* 取得件数分繰り返す */
		WHILE @@FETCH_STATUS <> -1
		BEGIN
			/* 返品伝票については、仕入数量・店舗仕入金額・仕入金額の符号を逆転させる */
			IF @vcrKbn = 1
			BEGIN
				SET @vcrSu = -1 * @vcrSu
				SET @vcrTenpoKin = -1 * @vcrTenpoKin
				SET @vcrHonbuKin = -1 * @vcrHonbuKin
			END
			
			/* 経費区分在庫計上区分=0（計上しない）の場合、経費科目は数量・金額を更新しない */
			IF @vcrKeihiKeijoKbn = 0 and @vcrKeihiKbn = 1
			BEGIN
				SET @vcrSu = 0
				SET @vcrTenpoKin = 0
				SET @vcrHonbuKin = 0
			END
			
			/* 在庫ﾌｧｲﾙ存在ﾁｪｯｸ */
			SET @intWork_Z = 0
			SET @vcrDateShime = 0
			SELECT
				 @intWork_Z = COUNT(*)
				,@vcrDateShime = MAX(年月)
				,@vcrTouLastShiireDate = ISNULL(MAX(当月末最終仕入日), '')
				,@vcrYokuLastShiireDate = ISNULL(MAX(翌月末最終仕入日), '')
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
			
			/* 対象月判定 */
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
			IF @vcrDate_Prev <> ''
			BEGIN
				IF dbo.fn_GetGetsudo(@vcrDate_Prev,@intKessan,@intGetudoFlg) = @vcrDateShime 
					SET @TsukiKbn_Prev = 0	/* 当月 */
				ELSE
					SET @TsukiKbn_Prev = 1	/* 翌月 */
			END
			
			/* 在庫F登録・更新 */
			IF @intWork_Z = 0
			BEGIN
				IF @vcrSu <> 0
				BEGIN
					/* 在庫ファイルが存在しない場合、仕入数量≠０ならば、G_在庫Fへ登録 */
					INSERT INTO G_在庫F
					(
						 企業CD
						,店舗CD
						,部門CD
						,企業食材CD
						,年月
						,当月仕入入庫数
						,当月仕入入庫金額
						,翌月仕入入庫数
						,翌月仕入入庫金額
						,現在庫数
						,現在庫金額
						,現移動平均単価
						,当月末最終仕入日
						,当月末本部最終仕入単価
						,当月末最終仕入単価
						,当月本部仕入入庫金額
						,翌月末最終仕入日
						,翌月末本部最終仕入単価
						,翌月末最終仕入単価
						,翌月本部仕入入庫金額
						,ﾕｰｻﾞID
						,更新日付
					)
					VALUES
					(
						 @vcrKigyo
						,@vcrTenpo
						,@vcrBumon
						,@vcrSyokuzaiCd
						,@vcrDateShime
						,CASE WHEN @TsukiKbn = 0 THEN @vcrSu ELSE 0 END
						,CASE WHEN @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END
						,CASE WHEN @TsukiKbn = 1 THEN @vcrSu ELSE 0 END
						,CASE WHEN @TsukiKbn = 1 THEN @vcrTenpoKin ELSE 0 END
						,@vcrSu
						,@vcrTenpoKin
						,ROUND((CASE WHEN @vcrSu = 0 THEN 0 ELSE @vcrTenpoKin / @vcrSu END), 2)
						,CASE WHEN @TsukiKbn = 0 THEN @vcrDate ELSE NULL END
						,@vcrHonbuTan
						,@vcrTenpoTan
						,CASE WHEN @TsukiKbn = 0 THEN @vcrHonbuKin ELSE 0 END
						,@vcrDate
						,@vcrHonbuTan
						,@vcrTenpoTan
						,CASE WHEN @TsukiKbn = 1 THEN @vcrHonbuKin ELSE 0 END
						,@UserID
						,@varSysDate
					)
				END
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
				AND 年月日 BETWEEN @vcrGetsudo_From AND @vcrGetsudo_To
				
				/* 在庫F更新前判定・最終仕入更新区分 (0:更新なし、1:今回データで更新、2:既存仕入伝票データで更新) */
				SET @intUpdateTypeOfLastShiire = dbo.fn_GetUpdateTypeOfLastShiire(@vcrKbn, @vcrSu, @vcrDate, @vcrDate_Prev, @TsukiKbn, @TsukiKbn_Prev, @vcrTouLastShiireDate, @vcrYokuLastShiireDate)
				
				IF NOT(@intUpdateTypeOfLastShiire = 0 AND @vcrSu = 0)
				BEGIN
					/* 在庫F更新（今回登録金額を加算） */
					UPDATE G_在庫F SET
						当月仕入入庫数		 = 当月仕入入庫数		 + CASE WHEN @TsukiKbn = 0 THEN @vcrSu ELSE 0 END,
						当月仕入入庫金額	 = 当月仕入入庫金額		 + CASE WHEN @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END,
						当月本部仕入入庫金額 = 当月本部仕入入庫金額	 + CASE WHEN @TsukiKbn = 0 THEN @vcrHonbuKin ELSE 0 END,
						翌月仕入入庫数		 = 翌月仕入入庫数		 + CASE WHEN @TsukiKbn = 1 THEN @vcrSu ELSE 0 END,
						翌月仕入入庫金額	 = 翌月仕入入庫金額		 + CASE WHEN @TsukiKbn = 1 THEN @vcrTenpoKin ELSE 0 END,
						翌月本部仕入入庫金額 = 翌月本部仕入入庫金額	 + CASE WHEN @TsukiKbn = 1 THEN @vcrHonbuKin ELSE 0 END,
						現在庫数			 = 現在庫数				 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrSu ELSE 0 END, 
						現在庫金額			 = 現在庫金額			 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrTenpoKin ELSE 0 END,
						現移動平均単価		 =  ROUND((CASE WHEN (現在庫数 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrSu ELSE 0 END) = 0
													   THEN 0
													   ELSE (現在庫金額 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrTenpoKin ELSE 0 END)
													        / (現在庫数 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrSu ELSE 0 END)
													   END
													  ),2),
						当月棚卸出庫数		 = 当月棚卸出庫数		 + CASE WHEN @vcrDate <= @vcrDateTana AND @TsukiKbn = 0 THEN @vcrSu ELSE 0 END,
						当月棚卸出庫金額	 = 当月棚卸出庫金額		 + CASE WHEN @vcrDate <= @vcrDateTana AND @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END,
						翌月棚卸出庫数		 = 翌月棚卸出庫数		 + CASE WHEN @vcrDate <= @vcrDateTana_Saishin AND ((@TsukiKbn = 1) OR (@TsukiKbn = 0 AND '0000/00/00' = @vcrDateTana))
																	   THEN @vcrSu
																	   ELSE 0
																	   END,
						翌月棚卸出庫金額	 = 翌月棚卸出庫金額		 + CASE WHEN @vcrDate <= @vcrDateTana_Saishin AND ((@TsukiKbn = 1) OR (@TsukiKbn = 0 AND '0000/00/00' = @vcrDateTana))
																	   THEN @vcrTenpoKin
																	   ELSE 0
																	   END,
						当月末最終仕入日
							  = CASE WHEN @intUpdateTypeOfLastShiire = 1 AND @TsukiKbn = 0
								THEN CASE WHEN (CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END) <= @vcrDate THEN @vcrDate ELSE 当月末最終仕入日 END
								ELSE 当月末最終仕入日
								END,
						当月末本部最終仕入単価
							  = CASE WHEN @intUpdateTypeOfLastShiire = 1 AND @TsukiKbn = 0
								THEN CASE WHEN (CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END) <= @vcrDate THEN @vcrHonbuTan ELSE 当月末本部最終仕入単価 END
								ELSE 当月末本部最終仕入単価
								END,
						当月末最終仕入単価
							  = CASE WHEN @intUpdateTypeOfLastShiire = 1 AND @TsukiKbn = 0
								THEN CASE WHEN (CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END) <= @vcrDate THEN @vcrTenpoTan ELSE 当月末最終仕入単価 END
								ELSE 当月末最終仕入単価
								END,
						翌月末最終仕入日
							  = CASE WHEN @intUpdateTypeOfLastShiire = 1 AND (CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END) <= @vcrDate
								THEN @vcrDate
								ELSE 翌月末最終仕入日
								END,
						翌月末本部最終仕入単価
							  = CASE WHEN @intUpdateTypeOfLastShiire = 1 AND (CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END) <= @vcrDate
								THEN @vcrHonbuTan
								ELSE 翌月末本部最終仕入単価
								END,
						翌月末最終仕入単価
							  = CASE WHEN @intUpdateTypeOfLastShiire = 1 AND (CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END) <= @vcrDate
								THEN @vcrTenpoTan
								ELSE 翌月末最終仕入単価
								END,
						ﾕｰｻﾞID = @UserID,
						更新日付 = @varSysDate
					WHERE
						企業CD = @vcrKigyo
					AND 店舗CD = @vcrTenpo
					AND 部門CD = @vcrBumon
					AND 企業食材CD = @vcrSyokuzaiCd
					
					IF @@error <> 0 GOTO Error_RollBack
				END
				
				IF @intUpdateTypeOfLastShiire = 2
				BEGIN
					/* 既存仕入伝票データで最終仕入を更新 */
					SET @vcrTouLastShiireDate = NULL
					SET @vcrTouLastHonbuTanka = NULL
					SET @vcrTouLastTenpoTanka = NULL
					SET @vcrYokuLastShiireDate = NULL
					SET @vcrYokuLastHonbuTanka = NULL
					SET @vcrYokuLastTenpoTanka = NULL
					
					/* 当月最終仕入情報取得 */
					SELECT TOP 1
						 @vcrTouLastShiireDate = [S_仕入伝票HF].[精算仕入日]
						,@vcrTouLastHonbuTanka = [S_仕入伝票MF].[仕入単価]
						,@vcrTouLastTenpoTanka = [S_仕入伝票MF].[店舗仕入単価]
					FROM
						[S_仕入伝票HF]
					INNER JOIN
						[S_仕入伝票MF]
					ON
						[S_仕入伝票MF].[企業CD] = [S_仕入伝票HF].[企業CD]
					AND [S_仕入伝票MF].[企業伝票番号] = [S_仕入伝票HF].[企業伝票番号]
					WHERE
						[S_仕入伝票HF].[企業CD] = @vcrKigyo
					AND [S_仕入伝票HF].[店舗CD] = @vcrTenpo
					AND ([S_仕入伝票HF].[部門CD] = @vcrBumon OR @vcrTankaKbnS = 1)
					AND [S_仕入伝票MF].[企業食材CD] = @vcrSyokuzaiCd
					AND [S_仕入伝票MF].[仕入数量] > 0
					AND [S_仕入伝票HF].[伝票区分] = 0
					AND [S_仕入伝票HF].[精算仕入日] BETWEEN @vcrGetsudo_From AND @vcrGetsudo_To
					ORDER BY
						 [S_仕入伝票HF].[精算仕入日] DESC
						,[S_仕入伝票HF].[更新日付] DESC
					
					/* 翌月範囲 */
					SELECT
						 @vcrGetsudoNext_From = 開始日
						,@vcrGetsudoNext_To = 終了日
					FROM
						dbo.fn_GetGetsudoHanni(CONVERT(VARCHAR(7), DATEADD(m,1,CONVERT(datetime,@vcrDateShime + '/01')), 111),@intKessan,@intGetudoFlg)
					
					/* 当月～翌月最終仕入情報取得 */
					SELECT TOP 1
						 @vcrYokuLastShiireDate = [S_仕入伝票HF].[精算仕入日]
						,@vcrYokuLastHonbuTanka = [S_仕入伝票MF].[仕入単価]
						,@vcrYokuLastTenpoTanka = [S_仕入伝票MF].[店舗仕入単価]
					FROM
						[S_仕入伝票HF]
					INNER JOIN
						[S_仕入伝票MF]
					ON
						[S_仕入伝票MF].[企業CD] = [S_仕入伝票HF].[企業CD]
					AND [S_仕入伝票MF].[企業伝票番号] = [S_仕入伝票HF].[企業伝票番号]
					WHERE
						[S_仕入伝票HF].[企業CD] = @vcrKigyo
					AND [S_仕入伝票HF].[店舗CD] = @vcrTenpo
					AND ([S_仕入伝票HF].[部門CD] = @vcrBumon OR @vcrTankaKbnS = 1)
					AND [S_仕入伝票MF].[企業食材CD] = @vcrSyokuzaiCd
					AND [S_仕入伝票MF].[仕入数量] > 0
					AND [S_仕入伝票HF].[伝票区分] = 0
					AND [S_仕入伝票HF].[精算仕入日] BETWEEN @vcrGetsudo_From AND @vcrGetsudoNext_To
					ORDER BY
						 [S_仕入伝票HF].[精算仕入日] DESC
						,[S_仕入伝票HF].[更新日付] DESC
					
					/* 在庫F更新（最終仕入） */
					UPDATE G_在庫F SET
						 当月末最終仕入日		= @vcrTouLastShiireDate
						,当月末本部最終仕入単価	= ISNULL(@vcrTouLastHonbuTanka, 前月末本部最終仕入単価)
						,当月末最終仕入単価		= ISNULL(@vcrTouLastTenpoTanka, 前月末最終仕入単価)
						,翌月末最終仕入日		= @vcrYokuLastShiireDate
						,翌月末本部最終仕入単価	= ISNULL(@vcrYokuLastHonbuTanka, 前月末本部最終仕入単価)
						,翌月末最終仕入単価		= ISNULL(@vcrYokuLastTenpoTanka, 前月末最終仕入単価)
						,ﾕｰｻﾞID = @UserID
						,更新日付 = @varSysDate
					WHERE
						企業CD = @vcrKigyo
					AND 店舗CD = @vcrTenpo
					AND (部門CD = @vcrBumon OR @vcrTankaKbnS = 1)
					AND 企業食材CD = @vcrSyokuzaiCd
				END
			END
			
			IF @@error <> 0 GOTO Error_RollBack
			
			IF @vcrTankaKbnS = 1 AND ((@intWork_Z = 0 AND @vcrSu <> 0) OR @intUpdateTypeOfLastShiire = 1)
			BEGIN
				/* 単価計算区分2=1（店舗単位）の場合、他部門の最終仕入単価情報を更新 */
				UPDATE G_在庫F SET
					当月末最終仕入日
						  = CASE WHEN @TsukiKbn = 0
							THEN CASE WHEN (CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END) <= @vcrDate THEN @vcrDate ELSE 当月末最終仕入日 END
							ELSE 当月末最終仕入日
							END,
					当月末本部最終仕入単価
						  = CASE WHEN @TsukiKbn = 0
							THEN CASE WHEN (CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END) <= @vcrDate THEN @vcrHonbuTan ELSE 当月末本部最終仕入単価 END
							ELSE 当月末本部最終仕入単価
							END,
					当月末最終仕入単価
						  = CASE WHEN  @TsukiKbn = 0
							THEN CASE WHEN (CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END) <= @vcrDate THEN @vcrTenpoTan ELSE 当月末最終仕入単価 END
							ELSE 当月末最終仕入単価
							END,
					翌月末最終仕入日
						  = CASE WHEN (CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END) <= @vcrDate
							THEN @vcrDate
							ELSE 翌月末最終仕入日
							END,
					翌月末本部最終仕入単価
						  = CASE WHEN (CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END) <= @vcrDate
							THEN @vcrHonbuTan
							ELSE 翌月末本部最終仕入単価
							END,
					翌月末最終仕入単価
						  = CASE WHEN (CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END) <= @vcrDate
							THEN @vcrTenpoTan
							ELSE 翌月末最終仕入単価
							END,
					ﾕｰｻﾞID = @UserID,
					更新日付 = @varSysDate
				WHERE
					企業CD = @vcrKigyo
				AND 店舗CD = @vcrTenpo
				AND 部門CD <> @vcrBumon
				AND 企業食材CD = @vcrSyokuzaiCd
				
				IF @@error <> 0 GOTO Error_RollBack
			END
			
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
					   @vcrKeihiKbn
		END
	END
	
	/* カーソルを閉じる */
	Close csrKoushinSyokuzai
		
	/* カーソルを削除 */
	DEALLOCATE csrKoushinSyokuzai
END
/* M_在庫ｺﾝﾄﾛｰﾙが存在する企業のみ在庫調整(追加)を行う ココマデ */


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

