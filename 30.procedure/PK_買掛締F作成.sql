if exists (select * from sysobjects where id = object_id('PK_買掛締F作成') and sysstat & 0xf = 4)
	drop procedure PK_買掛締F作成
GO

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名      : PK_買掛締F作成
//  機能概要    : PK_買掛締F作成
//  引数        : 
//  戻り値      : 
//  備考        : 
//  更新履歴    : 2001/04/12 Ver 001 by 中本
//              : 2001/11/21 Rev. 1.1.0 店舗請求単位(消費税計算区分=2)対応
//              : 2002/06/06 Rev. 1.1.1 消費税計算区分=1時の更新不具合対応
//              : 2006/03/13 Rev. 6.3.13 締対象期間の求め方変更 山村
//              : 2007/02/14 Rev. 7.2.14 金額がﾏｲﾅｽ時の消費税見直し 山村
//              : 2010/08/18 Rev. 10.8.18 締区分(0:本締、1:仮締)対応 山村
//              : 2010/12/22 Rev. 10.12.22 部門別買掛対応 鈴木
//              : 2012/01/13 Rev. 12.1.13 伝票単位時のフラグ取得処理を追加　東嶋
//              : 2013/07/03 Rev. 13.7.3 センターフィー対応（広島駅弁当） by 酒匂
//              : 2014/03/12 Rev. 14.3.12 消費税8％対応　by 酒匂
//              : 2014/04/16 Rev. 14.4.16 調整伝票出力店舗変更対応　by 西野
//              : Rev.16.5.4   センターフィー伝票作成対象の取得方法変更 by 鈴木
//              : Rev.16.10.4  No.16_036 売掛元帳機能追加対応 by 佐藤
//              : Rev.17.1.30  No.17_073 センターフィー伝票の作成処理を削除 by 松尾
//              : Rev.18.3.16 【保守対応】伝票取得処理に行ロックとトランザクション処理を追加  by 末永
//              : Rev.19.5.29  No.18_015 軽減税率対応(s-57)  by 白水
//              : Rev.19.12.9  help-4989 前月繰越残高の計算式修正 by 鈴木
//              : Rev.23.12.12 V2A9-861 トーホー様買掛システム（2次フェーズ）（s-1263） by 鈴木
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

CREATE PROCEDURE PK_買掛締F作成
      @ShimeKbn       numeric(1,0)    /* 締区分(0:本締,1:仮締) */
    , @KigyoCd        numeric(8,0)    /* 企業CD */
    , @vcrShimeYM     varchar(7)      /* 締年月 */
    , @vcrShimeD      varchar(2)      /* 締日 */
    , @ShiiresakiCode numeric(8,0)    /* 仕入先CD */
    , @TaxKeisanKubun numeric(1,0)    /* 消費税計算区分(0:企業請求単位 1:伝票単位 2:店舗請求単位 3:部門請求単位 9:帳合仕入先請求単位) ※9はGNP060からのコール専用 */
    , @UserID         varchar(8)      /* ユーザーＩＤ */
    , @AspitID        nvarchar(60)    /* AspitID */
    , @intRetFlg      int Output      /* (OUT)戻り値 */
    , @intErrorNo     int Output      /* (OUT)エラー番号 */
AS

SET NoCount ON

/*------------------------------------------------------------------------*/
/*                             ワーク定義                                 */
/*------------------------------------------------------------------------*/
DECLARE @agstrQuery             nvarchar(4000)      /* SQL文 */
DECLARE @vcrShimebi             varchar(10)         /* 締日 */
DECLARE @vcrLastShimebi         varchar(10)         /* 前回締日 */

DECLARE @numZeinkaiZandaka      numeric(10,0)       /* 前月買掛残高 */
DECLARE @numShiharaigaku        numeric(10,0)       /* 当月支払高 */
DECLARE @numShiiregaku          numeric(10,0)       /* 当月仕入高 */
DECLARE @numShouhizeigaku       numeric(10,0)       /* 当月仕入消費税高 */
DECLARE @numZandaka             numeric(10,0)       /* 当月買掛残高 */

DECLARE @numShouhizeigaku_Honbu numeric(12,2)       /* 本部当月消費税高 */
DECLARE @numShouhizeigaku_Tenpo numeric(12,2)       /* 店舗当月消費税高 */
DECLARE @intShouhizeiketa       int                 /* 消費税端数桁数 */
DECLARE @intShouhizeiHasuShoriKbn   int             /* 消費税端数処理区分 */
DECLARE @intShouhizeiKbn        int                 /* 消費税区分 */

DECLARE @numDenpyoShouhizei_Honbu   numeric(10,0)   /* 本部伝票外税消費税金額 */
DECLARE @numDenpyoShouhizei_Tenpo   numeric(10,0)   /* 店舗伝票外税消費税金額 */

DECLARE @numDenpyoNo            numeric(8,0)        /* 伝票番号 */
DECLARE @vcrSeisanShiirebi      varchar(10)         /* S_仕入伝票HFの精算仕入日 */
DECLARE @vcrSeisanShiirebi_Kaishibi varchar(10)		/* S_仕入伝票HFの精算仕入日(開始日) */
DECLARE @ErrorNo                numeric(4,0)        /* ErrorNumberを格納*/
DECLARE @intKetaKbn             int                 /* Round時の引数 */
DECLARE @numKirisute            numeric(3,0)        /* Round時の引数 */

DECLARE @numShouhizeiChosei_Honbu numeric(10,0)     /* 本部伝票外税消費税金額 */
DECLARE @numShouhizeiChosei_Tenpo numeric(10,0)     /* 店舗伝票外税消費税金額 */

DECLARE @numTenpoCd             numeric(4,0)        /* 店舗CD */
DECLARE @numBumonCd             numeric(4,0)        /* 部門CD */
DECLARE @numKamokuCd            numeric(4,0)        /* 科目CD */
DECLARE @numEigyoshoCd          numeric(3,0)        /* 仕入先営業所CD */

DECLARE @numTogetuShiire        numeric(10,0)       /* 当月仕入高(企業) */
DECLARE @numTogetuShiireSyohizei numeric(10,0)      /* 当月仕入消費税(企業) */
DECLARE @numTogetuShiireSotozeiSyohizei numeric(10,0)      /* 当月仕入外税消費税(企業) */

DECLARE @numSyoninkbn           numeric(1,0)        /* 買掛締承認区分 */
DECLARE @numSyoninFlg           numeric(1,0)        /* 承認ﾌﾗｸﾞ(S_買掛仮締F登録用) */
DECLARE @numDenpyoShouhizeiTaisyo_Honbu numeric(10,0)       /* 本部外税対象金額 */
DECLARE @numDenpyoTogetuShouhizeiTaisyo_Honbu numeric(10,0) /* 当月本部外税対象金額 */
DECLARE @numZandakaKanrikbn           numeric(1,0)        /* 残高管理区分 */

DECLARE @ret                                 int            /* リターンコード */
DECLARE @varSysDate26                        varchar(26)    /* ｼｽﾃﾑ日付(ミリ秒精度) */
DECLARE @varSysDate                          varchar(19)    /* ｼｽﾃﾑ日付 */

DECLARE @numKigyoCode                        numeric(8,0)   /* OUT_企業CD */
DECLARE @numShiieresakiCode                  numeric(8,0)   /* OUT_仕入先CD */
DECLARE @numTenpoCode                        numeric(4,0)   /* 店舗CD */
DECLARE @numBumonCode                        numeric(4,0)   /* 部門CD */
DECLARE @numOldTaxRateFlg                    numeric(1,0)   /* 旧税率ﾌﾗｸﾞ */
DECLARE @varShiireDay                        varchar(10)	/* 精算仕入日 */
DECLARE @numKamokuCode                       numeric(4,0)   /* 科目CD */
DECLARE @numShiireskiOfficeCode              numeric(8,0)   /* 仕入先営業所CD */
DECLARE @numChoaiShiireskiCode               numeric(8,0)   /* 帳合仕入先CD */
DECLARE @monSyohizeiRate                     money          /* 消費税率 */
DECLARE @monSyohizeiRateReduced              money          /* 消費税率_軽減 */
DECLARE @numTenpoTotalKingaku                numeric(8,0)   /* 店舗伝票合計金額 */
DECLARE @numTenpoSotozeiTaisyo               numeric(8,0)   /* OUT_店舗伝票外税対象金額 */
DECLARE @numTenpoSotozeiTaisyoStandard       numeric(8,0)   /* OUT_店舗伝票外税対象金額_標準税率対象 */
DECLARE @numTenpoSotozeiTaisyoReduced        numeric(8,0)   /* OUT_店舗伝票外税対象金額_軽減税率対象 */
DECLARE @numTenpoSotozeiSyohizei             numeric(8,0)   /* OUT_店舗伝票外税消費税金額 */
DECLARE @numTenpoSotozeiSyohizeiStandard     numeric(8,0)   /* OUT_店舗伝票外税消費税金額_標準税率対象 */
DECLARE @numTenpoSotozeiSyohizeiReduced      numeric(8,0)   /* OUT_店舗伝票外税消費税金額_軽減税率対象 */   
DECLARE @numTenpoUtiseiTaisyo                numeric(8,0)   /* OUT_店舗伝票内税対象金額 */
DECLARE @numTenpoUtiseiTaisyoStandard        numeric(8,0)   /* OUT_店舗伝票内税対象金額_標準税率対象 */
DECLARE @numTenpoUtiseiTaisyoReduced         numeric(8,0)   /* OUT_店舗伝票内税対象金額_軽減税率対象 */
DECLARE @numTenpoUtiseiSyohizei              numeric(8,0)   /* OUT_店舗伝票内税消費税金額 */   
DECLARE @numTenpoUtiseiSyohizeiStandard      numeric(8,0)   /* OUT_店舗伝票内税消費税金額_標準税率対象 */   
DECLARE @numTenpoUtiseiSyohizeiReduced       numeric(8,0)   /* OUT_店舗伝票内税消費税金額_軽減税率対象 */
DECLARE @numTenpoHikazeiTaisyo               numeric(8,0)   /* OUT_店舗伝票非課税対象金額 */   
DECLARE @numDenpyoTotalKingaku               numeric(8,0)   /* OUT_伝票合計金額 */
DECLARE @numDenpyoSotozeiTaisyo              numeric(8,0)   /* OUT_伝票外税対象金額 */
DECLARE @numDenpyoSotozeiTaisyoStandard      numeric(8,0)   /* OUT_伝票外税対象金額_標準税率対象 */
DECLARE @numDenpyoSotozeiTaisyoReduced       numeric(8,0)   /* OUT_伝票外税対象金額_軽減税率対象 */
DECLARE @numDenpyoSotozeiSyohizei            numeric(8,0)   /* OUT_伝票外税消費税金額 */
DECLARE @numDenpyoSotozeiSyohizeiStandard    numeric(8,0)   /* OUT_伝票外税消費税金額_標準税率対象 */
DECLARE @numDenpyoSotozeiSyohizeiReduced     numeric(8,0)   /* OUT_伝票外税消費税金額_軽減税率対象 */
DECLARE @numDenpyoUtiseiTaisyo               numeric(8,0)   /* OUT_伝票内税対象金額 */
DECLARE @numDenpyoUtiseiTaisyoStandard       numeric(8,0)   /* OUT_伝票内税対象金額_標準税率対象 */
DECLARE @numDenpyoUtiseiTaisyoReduced        numeric(8,0)   /* OUT_伝票内税対象金額_軽減税率対象 */   
DECLARE @numDenpyoUtiseiSyohizei             numeric(8,0)   /* OUT_伝票内税消費税金額 */
DECLARE @numDenpyoUtiseiSyohizeiStandard     numeric(8,0)   /* OUT_伝票内税消費税金額_標準税率対象 */
DECLARE @numDenpyoUtiseiSyohizeiReduced      numeric(8,0)   /* OUT_伝票内税消費税金額_軽減税率対象 */   
DECLARE @numDenpyoHikazeiTaisyo              numeric(8,0)   /* OUT_伝票非課税対象金額 */
/*------------------------------------------------------------------------*/
/*                                処理                                    */
/*------------------------------------------------------------------------*/
/* 締年月日 */
SET @vcrShimebi = @vcrShimeYM + '/' + @vcrShimeD 
/* 前月締年月日を取得*/
SET @vcrLastShimebi = SUBSTRING(REPLACE(CONVERT(varchar,dateadd(m,-1,@vcrShimeYM + '/01'),120),'-','/'),1,7) 



/*------------------------------------------------------*/
/*  買掛締承認区分・残高管理区分を取得  */
/*------------------------------------------------------*/
SELECT
    @numSyoninkbn = 買掛締承認区分 
   ,@numZandakaKanrikbn = 残高管理区分 
	
FROM 
    M_企業仕入先
WHERE 
    企業CD = @KigyoCd AND
    仕入先CD = @ShiiresakiCode 	
-- ErrCheck
SET @ErrorNo = @@error
IF @ErrorNo <> 0
BEGIN
    SET @intRetFlg = 6
    SET @intErrorNo = @ErrorNo 
    RETURN 0
END

/*------------------------------------------------------*/
/*  科目CDの最小値取得									*/
/*------------------------------------------------------*/
SELECT
	@numKamokuCd = Min(科目CD)
FROM 
	M_科目
WHERE 
	企業CD = @KigyoCd
-- ErrCheck
SET @ErrorNo = @@error
IF @ErrorNo <> 0
BEGIN
	SET @intRetFlg = 99
	SET @intErrorNo = @ErrorNo 
	RETURN 0
END

/*------------------------------------------------------*/
/*           S_買掛締Fより前月買掛残高を取得            */
/*------------------------------------------------------*/
SELECT
    @numZeinkaiZandaka = 当月買掛残高 
    ,@vcrLastShimebi = 買掛締年月日
FROM 
    S_買掛締F
WHERE 
    企業CD = @KigyoCd AND
    仕入先CD = @ShiiresakiCode AND	
    left(買掛締年月日,7) = @vcrLastShimebi
-- ErrCheck
SET @ErrorNo = @@error
IF @ErrorNo <> 0
BEGIN
    SET @intRetFlg = 5
    SET @intErrorNo = @ErrorNo 
    RETURN 0
END

IF @numZeinkaiZandaka IS NULL
BEGIN
    SET @numZeinkaiZandaka = 0 
    SET @vcrLastShimebi = @vcrLastShimebi + '/' + @vcrShimeD
END

--M_企業仕入先.残高管理区分＝0（残高管理しない）の場合、前月買掛残高=0をセット
IF (@numZandakaKanrikbn = 0)
BEGIN
	SET @numZeinkaiZandaka = 0
END

/*------------------------------------------------------*/
/*          K_支払伝票HFより当月支払高を取得            */
/*------------------------------------------------------*/
SELECT
    @numShiharaigaku = SUM(伝票合計金額) 
FROM 
    K_支払伝票HF
WHERE 
    企業CD = @KigyoCd AND
    仕入先CD = @ShiiresakiCode AND	
    支払日 > @vcrLastShimebi AND 支払日 <= @vcrShimebi
-- ErrCheck
SET @ErrorNo = @@error
IF @ErrorNo <> 0
BEGIN
    SET @intRetFlg = 6
    SET @intErrorNo = @ErrorNo 
    RETURN 0
END

IF @numShiharaigaku IS NULL
    SET @numShiharaigaku = 0 

/*-------------------------------------------------------------*/
/*  W_消費税計算_買掛締より当月仕入高、当月仕入消費税高を取得  */
/*-------------------------------------------------------------*/

--処理開始時間(SYSTEM日付)を取得 
SET @varSysDate26=REPLACE(CONVERT(varchar,GETDATE(),121),'-','/')	 
SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')	 

--W_消費税計算_買掛締の登録前に事前削除
DELETE FROM 
    W_消費税計算_買掛締
WHERE 
    作成日時 = @varSysDate26 AND
    AspitID  = @AspitID

-- ErrCheck
SET @ErrorNo = @@error
IF @ErrorNo <> 0
BEGIN
    SET @intRetFlg = 18
    SET @intErrorNo = @ErrorNo 
    RETURN 0
END

--W_消費税計算_買掛締の登録
INSERT INTO W_消費税計算_買掛締(
 作成日時
,AspitID
,IN_企業CD
,IN_仕入先CD
,IN_買掛締月度
,IN_M企業仕入先_締日
,IN_M企業仕入先_消費税区分
,IN_M企業仕入先_消費税計算区分
,IN_M企業仕入先_消費税端数処理区分
,IN_M企業仕入先_合計端数桁数
,IN_M企業仕入先_合計端数処理区分
,IN_M企業仕入先_調整伝票出力店舗
,IN_M企業仕入先_消費税計算方法切替月度
,IN_M企業仕入先_消費税計算方法区分
,IN_M企業仕入先_消費税端数桁数
)
SELECT
 @varSysDate26
,@AspitID
,@KigyoCd
,@ShiiresakiCode
,@vcrShimeYM
,締日
,消費税区分
,CASE WHEN @TaxKeisanKubun = 9 THEN @TaxKeisanKubun ELSE 消費税計算区分 END
,消費税端数処理区分
,合計端数桁数
,合計端数処理区分
,調整伝票出力店舗
,消費税計算方法切替月度
,消費税計算方法区分
,消費税端数桁数
FROM 
    M_企業仕入先
WHERE 
    企業CD = @KigyoCd AND
    仕入先CD = @ShiiresakiCode

-- ErrCheck
SET @ErrorNo = @@error
IF @ErrorNo <> 0
BEGIN
    SET @intRetFlg = 18
    SET @intErrorNo = @ErrorNo 
    RETURN 0
END

--プロシージャ[PW_消費税計算_買掛締]の実行
EXECUTE @ret = PW_消費税計算_買掛締 @varSysDate26,@AspitID

IF @ret <> 0
BEGIN
    SET @intRetFlg = 18
    SET @intErrorNo = @ErrorNo
    RETURN 0
END


--W_消費税計算_買掛締より当月仕入高、当月仕入消費税高を取得
SELECT
    @numTogetuShiire = OUT_当月仕入金額
    , @numTogetuShiireSyohizei = OUT_当月仕入消費税金額
    , @numTogetuShiireSotozeiSyohizei = OUT_当月仕入外税消費税金額
FROM 
    W_消費税計算_買掛締
WHERE 
    作成日時 = @varSysDate26 AND
    AspitID  = @AspitID AND
    IN_企業CD   = @KigyoCd AND
    IN_仕入先CD = @ShiiresakiCode 

-- ErrCheck
SET @ErrorNo = @@error
IF @ErrorNo <> 0
BEGIN
    SET @intRetFlg = 7
    SET @intErrorNo = @ErrorNo 
    RETURN 0
END


--M_企業仕入先.消費税計算区分＝0,2,3,9（企業請求単位／店舗請求単位／部門請求単位／帳合仕入先請求単位計算）時
IF @TaxKeisanKubun <> 1
BEGIN

    --W_消費税計算_買掛締_調整伝票HFのレコードを取得
    DECLARE csrChoseiDenpyoDate CURSOR FOR    
	SELECT
        OUT_企業CD
       ,OUT_仕入先CD
       ,OUT_店舗CD
       ,OUT_部門CD
       ,OUT_旧税率フラグ
       ,OUT_精算仕入日
       ,OUT_科目CD
       ,OUT_仕入先営業所CD
       ,OUT_帳合仕入先CD
       ,OUT_消費税率
       ,OUT_消費税率_軽減
       ,OUT_店舗伝票合計金額
       ,OUT_店舗伝票外税対象金額
       ,OUT_店舗伝票外税対象金額_標準税率対象
       ,OUT_店舗伝票外税対象金額_軽減税率対象
       ,OUT_店舗伝票外税消費税金額
       ,OUT_店舗伝票外税消費税金額_標準税率対象
       ,OUT_店舗伝票外税消費税金額_軽減税率対象
       ,OUT_店舗伝票内税対象金額
       ,OUT_店舗伝票内税対象金額_標準税率対象
       ,OUT_店舗伝票内税対象金額_軽減税率対象
       ,OUT_店舗伝票内税消費税金額
       ,OUT_店舗伝票内税消費税金額_標準税率対象
       ,OUT_店舗伝票内税消費税金額_軽減税率対象
       ,OUT_店舗伝票非課税対象金額
       ,OUT_伝票合計金額
       ,OUT_伝票外税対象金額
       ,OUT_伝票外税対象金額_標準税率対象
       ,OUT_伝票外税対象金額_軽減税率対象
       ,OUT_伝票外税消費税金額
       ,OUT_伝票外税消費税金額_標準税率対象
       ,OUT_伝票外税消費税金額_軽減税率対象
       ,OUT_伝票内税対象金額
       ,OUT_伝票内税対象金額_標準税率対象
       ,OUT_伝票内税対象金額_軽減税率対象
       ,OUT_伝票内税消費税金額
       ,OUT_伝票内税消費税金額_標準税率対象
       ,OUT_伝票内税消費税金額_軽減税率対象
       ,OUT_伝票非課税対象金額
    FROM 
        W_消費税計算_買掛締_調整伝票HF
    WHERE 
        作成日時 = @varSysDate26 AND
        AspitID  = @AspitID

    -- ErrCheck
    SET @ErrorNo = @@error
    IF @ErrorNo <> 0
    BEGIN
        SET @intRetFlg = 8
        SET @intErrorNo = @ErrorNo 
        RETURN 0
    END

    /* カーソルを開く */
    OPEN csrChoseiDenpyoDate
    
    /* レコードデータの読込 */
    FETCH NEXT FROM csrChoseiDenpyoDate INTO
        @numKigyoCode 
       ,@numShiieresakiCode 
       ,@numTenpoCode 
       ,@numBumonCode 
       ,@numOldTaxRateFlg
       ,@varShiireDay
       ,@numKamokuCode
       ,@numShiireskiOfficeCode
       ,@numChoaiShiireskiCode
       ,@monSyohizeiRate
       ,@monSyohizeiRateReduced
       ,@numTenpoTotalKingaku
       ,@numTenpoSotozeiTaisyo
       ,@numTenpoSotozeiTaisyoStandard
       ,@numTenpoSotozeiTaisyoReduced
       ,@numTenpoSotozeiSyohizei
       ,@numTenpoSotozeiSyohizeiStandard
       ,@numTenpoSotozeiSyohizeiReduced
       ,@numTenpoUtiseiTaisyo
       ,@numTenpoUtiseiTaisyoStandard
       ,@numTenpoUtiseiTaisyoReduced
       ,@numTenpoUtiseiSyohizei
       ,@numTenpoUtiseiSyohizeiStandard
       ,@numTenpoUtiseiSyohizeiReduced
       ,@numTenpoHikazeiTaisyo
       ,@numDenpyoTotalKingaku
       ,@numDenpyoSotozeiTaisyo
       ,@numDenpyoSotozeiTaisyoStandard
       ,@numDenpyoSotozeiTaisyoReduced
       ,@numDenpyoSotozeiSyohizei
       ,@numDenpyoSotozeiSyohizeiStandard
       ,@numDenpyoSotozeiSyohizeiReduced
       ,@numDenpyoUtiseiTaisyo
       ,@numDenpyoUtiseiTaisyoStandard
       ,@numDenpyoUtiseiTaisyoReduced
       ,@numDenpyoUtiseiSyohizei
       ,@numDenpyoUtiseiSyohizeiStandard
       ,@numDenpyoUtiseiSyohizeiReduced
       ,@numDenpyoHikazeiTaisyo

    /* 対象レコードがある場合のみ処理 */
    IF @@FETCH_STATUS <> -1 
    BEGIN
	    /* 件数分繰り返す */
        WHILE @@FETCH_STATUS <> -1 
        BEGIN
            /*--------------------------------------------------------------------*/
            /*    消費税調整分のS_仕入伝票HF、S_仕入伝票HF、S_仕入伝票MFを作成    */
            /*--------------------------------------------------------------------*/
            BEGIN TRANSACTION/* トランザクション */
            /* M_企業より最新伝票番号を取得 */
            SELECT 
                @numDenpyoNo = 
                    CASE
                        WHEN 仕入最終伝票番号 >= 仕入終了伝票番号 THEN 仕入開始伝票番号 
                        WHEN 仕入最終伝票番号 < 仕入終了伝票番号 THEN 仕入最終伝票番号 + 1 
                    END
            FROM 
                M_企業 WITH(ROWLOCK,UPDLOCK)
            WHERE 
                企業CD = @KigyoCd
            -- ErrCheck
            SET @ErrorNo = @@error
            IF @ErrorNo <> 0
            BEGIN
            ROLLBACK TRANSACTION/* ロールバック */
                SET @intRetFlg = 9
                SET @intErrorNo = @ErrorNo 
                RETURN 0
            END
                
            /* M_企業の仕入最終伝票番号を更新 */
            UPDATE 
                M_企業
            SET 
                仕入最終伝票番号 = @numDenpyoNo
                , ﾕｰｻﾞID = @UserID
                , 更新日付 = @varSysDate
            WHERE 
                企業CD = @KigyoCd
            -- ErrCheck
            SET @ErrorNo = @@error
            IF @ErrorNo <> 0
            BEGIN
            ROLLBACK TRANSACTION/* ロールバック */
                SET @intRetFlg = 10
                SET @intErrorNo = @ErrorNo 
                RETURN 0
            END

            COMMIT TRANSACTION/* コミット */		

            /* S_仕入伝票HF作成 */
            INSERT INTO S_仕入伝票HF(
                企業CD, 企業伝票番号, 店舗CD, 部門CD, 仕入先CD, 仕入先営業所CD, 科目CD, 精算仕入日
                , 検品区分, 伝票区分, 支払区分, 店舗伝票合計金額, 店舗伝票外税対象金額
                , 店舗伝票外税消費税金額, 伝票合計金額, 伝票外税対象金額, 伝票外税消費税金額
                , 検品日時, ﾕｰｻﾞID, 更新日付
                ,旧税率ﾌﾗｸﾞ
                ,店舗伝票外税対象金額_標準税率対象
                ,店舗伝票外税対象金額_軽減税率対象
                ,店舗伝票外税消費税金額_標準税率対象
                ,店舗伝票外税消費税金額_軽減税率対象
                ,伝票外税対象金額_標準税率対象
                ,伝票外税対象金額_軽減税率対象
                ,伝票外税消費税金額_標準税率対象
                ,伝票外税消費税金額_軽減税率対象
            ) VALUES (
                @numKigyoCode, @numDenpyoNo, @numTenpoCode, @numBumonCode, @numShiieresakiCode, @numShiireskiOfficeCode, @numKamokuCode, @varShiireDay
                , 0, 2, 0
                , @numTenpoTotalKingaku, @numTenpoSotozeiTaisyo, @numTenpoSotozeiSyohizei, @numDenpyoTotalKingaku, @numDenpyoSotozeiTaisyo, @numDenpyoSotozeiSyohizei
                , @varSysDate, @UserID, @varSysDate
                , @numOldTaxRateFlg
                , @numTenpoSotozeiTaisyoStandard
                , @numTenpoSotozeiTaisyoReduced
                , @numTenpoSotozeiSyohizeiStandard
                , @numTenpoSotozeiSyohizeiReduced
                , @numDenpyoSotozeiTaisyoStandard
                , @numDenpyoSotozeiTaisyoReduced
                , @numDenpyoSotozeiSyohizeiStandard
                , @numDenpyoSotozeiSyohizeiReduced
            )
            -- ErrCheck
            SET @ErrorNo = @@error
            IF @ErrorNo <> 0
            BEGIN
                SET @intRetFlg = 11
                SET @intErrorNo = @ErrorNo 
                RETURN 0
            END
                
            /* S_仕入伝票MF作成 */
            INSERT INTO S_仕入伝票MF(
                企業CD, 企業伝票番号, 行番号, ﾕｰｻﾞID, 更新日付, 税抜単価, 店舗税抜単価, 単価消費税, 店舗単価消費税
            )VALUES(
                @numKigyoCode, @numDenpyoNo, 1, @UserID, @varSysDate, 0, 0, 0, 0
            )
            -- ErrCheck
            SET @ErrorNo = @@error
            IF @ErrorNo <> 0
            BEGIN
                SET @intRetFlg = 12
                SET @intErrorNo = @ErrorNo 
                RETURN 0
            END	
            /* S_仕入伝票ｻﾌﾞHF作成 */
            INSERT INTO S_仕入伝票ｻﾌﾞHF(
                    企業CD
                ,企業伝票番号
                ,消費税率
                ,伝票内税消費税金額
                ,店舗伝票内税消費税金額
                ,ﾕｰｻﾞID
                ,更新日付
                ,消費税率_軽減
                ,店舗伝票内税対象金額
                ,店舗伝票内税対象金額_標準税率対象
                ,店舗伝票内税対象金額_軽減税率対象
                ,店舗伝票内税消費税金額_標準税率対象
                ,店舗伝票内税消費税金額_軽減税率対象
                ,伝票内税対象金額
                ,伝票内税対象金額_標準税率対象
                ,伝票内税対象金額_軽減税率対象
                ,伝票内税消費税金額_標準税率対象
                ,伝票内税消費税金額_軽減税率対象
                ,伝票非課税対象金額
                ,店舗伝票非課税対象金額
            ) VALUES (
                    @numKigyoCode
                , @numDenpyoNo
                , @monSyohizeiRate
                , @numDenpyoUtiseiSyohizei
                , @numTenpoUtiseiSyohizei
                , @UserID
                , @varSysDate
                , @monSyohizeiRateReduced
                , @numTenpoUtiseiTaisyo
                , @numTenpoUtiseiTaisyoStandard
                , @numTenpoUtiseiTaisyoReduced
                , @numTenpoUtiseiSyohizeiStandard
                , @numTenpoUtiseiSyohizeiReduced
                , @numDenpyoUtiseiTaisyo
                , @numDenpyoUtiseiTaisyoStandard
                , @numDenpyoUtiseiTaisyoReduced
                , @numDenpyoUtiseiSyohizeiStandard
                , @numDenpyoUtiseiSyohizeiReduced
                , @numDenpyoHikazeiTaisyo
                , @numTenpoHikazeiTaisyo
            )
            -- ErrCheck
            SET @ErrorNo = @@error
            IF @ErrorNo <> 0
            BEGIN
                SET @intRetFlg = 19
                SET @intErrorNo = @ErrorNo 
                RETURN 0
            END

            /* S_ﾄｰﾎｰ発注伝票付加情報HF 作成 ※帳合仕入先単位請求時のみ */
            IF @TaxKeisanKubun = 9
            BEGIN
                INSERT INTO S_ﾄｰﾎｰ発注伝票付加情報HF
                ( 企業CD
                , 企業伝票番号
                , 帳合仕入先CD
                , ﾕｰｻﾞID
                , 更新日付
                ) VALUES
                ( @numKigyoCode
                , @numDenpyoNo
                , CASE WHEN @numChoaiShiireskiCode = 0 THEN NULL ELSE @numChoaiShiireskiCode END
                , @UserID
                , @varSysDate
                )
                -- ErrCheck
                SET @ErrorNo = @@error
                IF @ErrorNo <> 0
                BEGIN
                    SET @intRetFlg = 18
                    SET @intErrorNo = @ErrorNo 
                    RETURN 0
                END
            END

            /* --次データを読み込み  */
            FETCH NEXT FROM csrChoseiDenpyoDate INTO
                @numKigyoCode 
               ,@numShiieresakiCode 
               ,@numTenpoCode 
               ,@numBumonCode 
               ,@numOldTaxRateFlg
               ,@varShiireDay
               ,@numKamokuCode
               ,@numShiireskiOfficeCode
               ,@numChoaiShiireskiCode
               ,@monSyohizeiRate
               ,@monSyohizeiRateReduced
               ,@numTenpoTotalKingaku
               ,@numTenpoSotozeiTaisyo
               ,@numTenpoSotozeiTaisyoStandard
               ,@numTenpoSotozeiTaisyoReduced
               ,@numTenpoSotozeiSyohizei
               ,@numTenpoSotozeiSyohizeiStandard
               ,@numTenpoSotozeiSyohizeiReduced
               ,@numTenpoUtiseiTaisyo
               ,@numTenpoUtiseiTaisyoStandard
               ,@numTenpoUtiseiTaisyoReduced
               ,@numTenpoUtiseiSyohizei
               ,@numTenpoUtiseiSyohizeiStandard
               ,@numTenpoUtiseiSyohizeiReduced
               ,@numTenpoHikazeiTaisyo
               ,@numDenpyoTotalKingaku
               ,@numDenpyoSotozeiTaisyo
               ,@numDenpyoSotozeiTaisyoStandard
               ,@numDenpyoSotozeiTaisyoReduced
               ,@numDenpyoSotozeiSyohizei
               ,@numDenpyoSotozeiSyohizeiStandard
               ,@numDenpyoSotozeiSyohizeiReduced
               ,@numDenpyoUtiseiTaisyo
               ,@numDenpyoUtiseiTaisyoStandard
               ,@numDenpyoUtiseiTaisyoReduced
               ,@numDenpyoUtiseiSyohizei
               ,@numDenpyoUtiseiSyohizeiStandard
               ,@numDenpyoUtiseiSyohizeiReduced
               ,@numDenpyoHikazeiTaisyo

	    END
    END
    
	/* カーソルを閉じる */
    Close csrChoseiDenpyoDate
    /* カーソルを削除 */
    DEALLOCATE csrChoseiDenpyoDate
END

IF @numSyoninkbn=1
    SET @numSyoninFlg=0
ELSE
    SET @numSyoninFlg=9


/* 当月買掛残高 = 前月買掛残高 - 当月支払高 + 当月仕入高 + 当月仕入外税消費税 */
SET @numZandaka = @numZeinkaiZandaka - @numShiharaigaku + @numTogetuShiire + @numTogetuShiireSotozeiSyohizei


/*------------------------------------------------------*/
/*                S_買掛締Fへデータ登録                 */
/*------------------------------------------------------*/
IF @ShimeKbn=0
BEGIN
    INSERT INTO S_買掛締F(
        企業CD, 仕入先CD, 買掛締年月日, 前月買掛残高, 当月仕入高, 当月仕入消費税高
        , 当月支払高, 当月買掛残高, ﾕｰｻﾞID, 更新日付
    )VALUES(
        @KigyoCd, @ShiiresakiCode, @vcrShimebi, @numZeinkaiZandaka, @numTogetuShiire, @numTogetuShiireSyohizei
        , @numShiharaigaku, @numZandaka, @UserID, @varSysDate
    )
END
ELSE
BEGIN
    INSERT INTO S_買掛仮締F(
        企業CD, 仕入先CD, 買掛締年月日, 前月買掛残高, 当月仕入高, 当月仕入消費税高
        , 当月支払高, 当月買掛残高, 当月仕入高_外税対象金額, 仮締処理日時, 仮締承認ﾌﾗｸﾞ
        , 仮締承認日時, ﾕｰｻﾞID, 更新日付
    )VALUES(
        @KigyoCd, @ShiiresakiCode, @vcrShimebi, @numZeinkaiZandaka, @numTogetuShiire, @numTogetuShiireSyohizei
        , @numShiharaigaku, @numZandaka, @numDenpyoTogetuShouhizeiTaisyo_Honbu, @varSysDate, @numSyoninFlg
        , '', @UserID, @varSysDate
    )
END
-- ErrCheck
SET @ErrorNo = @@error
IF @ErrorNo <> 0
BEGIN
    SET @intRetFlg = 13
    SET @intErrorNo = @ErrorNo
    RETURN 0
END

/*------------------------------------------------------*/
/*                S_買掛締Fへデータ更新                 */
/*------------------------------------------------------*/
IF @ShimeKbn=0
BEGIN
    /* S_買掛締Fを更新 */
    UPDATE 
        S_買掛締F
    SET 
          当月仕入高                                   = W_消費税計算_買掛締.OUT_当月仕入金額
        , 当月仕入高_外税対象金額                      = W_消費税計算_買掛締.OUT_当月仕入外税対象金額
        , 当月仕入高_外税対象金額_標準税率対象         = W_消費税計算_買掛締.OUT_当月仕入外税対象金額_標準税率対象
        , 当月仕入高_外税対象金額_軽減税率対象         = W_消費税計算_買掛締.OUT_当月仕入外税対象金額_軽減税率対象
		, 当月仕入高_外税対象金額_旧税率対象           = W_消費税計算_買掛締.OUT_当月仕入外税対象金額_旧税率対象
        , 当月仕入高_内税対象金額                      = W_消費税計算_買掛締.OUT_当月仕入内税対象金額
        , 当月仕入高_内税対象金額_標準税率対象         = W_消費税計算_買掛締.OUT_当月仕入内税対象金額_標準税率対象
        , 当月仕入高_内税対象金額_軽減税率対象         = W_消費税計算_買掛締.OUT_当月仕入内税対象金額_軽減税率対象
		, 当月仕入高_内税対象金額_旧税率対象           = W_消費税計算_買掛締.OUT_当月仕入内税対象金額_旧税率対象
        , 当月仕入消費税高                             = W_消費税計算_買掛締.OUT_当月仕入消費税金額
        , 当月仕入消費税高_外税消費税金額              = W_消費税計算_買掛締.OUT_当月仕入外税消費税金額
        , 当月仕入消費税高_外税消費税金額_標準税率対象 = W_消費税計算_買掛締.OUT_当月仕入外税消費税金額_標準税率対象
        , 当月仕入消費税高_外税消費税金額_軽減税率対象 = W_消費税計算_買掛締.OUT_当月仕入外税消費税金額_軽減税率対象
		, 当月仕入消費税高_外税消費税金額_旧税率対象   = W_消費税計算_買掛締.OUT_当月仕入外税消費税金額_旧税率対象
        , 当月仕入消費税高_内税消費税金額              = W_消費税計算_買掛締.OUT_当月仕入内税消費税金額
        , 当月仕入消費税高_内税消費税金額_標準税率対象 = W_消費税計算_買掛締.OUT_当月仕入内税消費税金額_標準税率対象
        , 当月仕入消費税高_内税消費税金額_軽減税率対象 = W_消費税計算_買掛締.OUT_当月仕入内税消費税金額_軽減税率対象
		, 当月仕入消費税高_内税消費税金額_旧税率対象   = W_消費税計算_買掛締.OUT_当月仕入内税消費税金額_旧税率対象
        , 消費税計算方法区分                           = W_消費税計算_買掛締.OUT_消費税計算方法区分
    FROM 
        S_買掛締F
        INNER JOIN W_消費税計算_買掛締 ON
        [企業CD] = [IN_企業CD] AND 
        [仕入先CD] = [IN_仕入先CD] AND 
        LEFT([買掛締年月日],7) = [IN_買掛締月度]
    WHERE 
    作成日時 = @varSysDate26 AND
    AspitID  = @AspitID AND
    企業CD = @KigyoCd AND
    仕入先CD = @ShiiresakiCode 	
END
ELSE
BEGIN
    /* S_買掛仮締Fを更新 */
    UPDATE 
        S_買掛仮締F
    SET 
          当月仕入高                                   = W_消費税計算_買掛締.OUT_当月仕入金額
        , 当月仕入高_外税対象金額                      = W_消費税計算_買掛締.OUT_当月仕入外税対象金額
        , 当月仕入高_外税対象金額_標準税率対象         = W_消費税計算_買掛締.OUT_当月仕入外税対象金額_標準税率対象
        , 当月仕入高_外税対象金額_軽減税率対象         = W_消費税計算_買掛締.OUT_当月仕入外税対象金額_軽減税率対象
		, 当月仕入高_外税対象金額_旧税率対象           = W_消費税計算_買掛締.OUT_当月仕入外税対象金額_旧税率対象
        , 当月仕入高_内税対象金額                      = W_消費税計算_買掛締.OUT_当月仕入内税対象金額
        , 当月仕入高_内税対象金額_標準税率対象         = W_消費税計算_買掛締.OUT_当月仕入内税対象金額_標準税率対象
        , 当月仕入高_内税対象金額_軽減税率対象         = W_消費税計算_買掛締.OUT_当月仕入内税対象金額_軽減税率対象
		, 当月仕入高_内税対象金額_旧税率対象           = W_消費税計算_買掛締.OUT_当月仕入内税対象金額_旧税率対象
        , 当月仕入消費税高                             = W_消費税計算_買掛締.OUT_当月仕入消費税金額
        , 当月仕入消費税高_外税消費税金額              = W_消費税計算_買掛締.OUT_当月仕入外税消費税金額
        , 当月仕入消費税高_外税消費税金額_標準税率対象 = W_消費税計算_買掛締.OUT_当月仕入外税消費税金額_標準税率対象
        , 当月仕入消費税高_外税消費税金額_軽減税率対象 = W_消費税計算_買掛締.OUT_当月仕入外税消費税金額_軽減税率対象
		, 当月仕入消費税高_外税消費税金額_旧税率対象   = W_消費税計算_買掛締.OUT_当月仕入外税消費税金額_旧税率対象
        , 当月仕入消費税高_内税消費税金額              = W_消費税計算_買掛締.OUT_当月仕入内税消費税金額
        , 当月仕入消費税高_内税消費税金額_標準税率対象 = W_消費税計算_買掛締.OUT_当月仕入内税消費税金額_標準税率対象
        , 当月仕入消費税高_内税消費税金額_軽減税率対象 = W_消費税計算_買掛締.OUT_当月仕入内税消費税金額_軽減税率対象
		, 当月仕入消費税高_内税消費税金額_旧税率対象   = W_消費税計算_買掛締.OUT_当月仕入内税消費税金額_旧税率対象
    FROM 
        S_買掛仮締F
        INNER JOIN W_消費税計算_買掛締 ON
        [企業CD] = [IN_企業CD] AND 
        [仕入先CD] = [IN_仕入先CD] AND 
        LEFT([買掛締年月日],7) = [IN_買掛締月度]
    WHERE 
    作成日時 = @varSysDate26 AND
    AspitID  = @AspitID AND
    企業CD = @KigyoCd AND
    仕入先CD = @ShiiresakiCode 	
END
    -- ErrCheck
    SET @ErrorNo = @@error
    IF @ErrorNo <> 0
    BEGIN
    SET @intRetFlg = 20
    SET @intErrorNo = @ErrorNo
    RETURN 0
    END
