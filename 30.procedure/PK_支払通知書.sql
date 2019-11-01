if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PK_支払通知書]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PK_支払通知書]
GO
SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PK_支払通知書
//  版数		: 003
//  機能概要	: WK_支払通知書HF、WK_支払通知書MF作成
//  引数		: 
//  戻り値	:
//  備考		:
//  更新履歴　	: 2001/02/19 Ver 001 by 中本
//  　　　　	: 2001/03/06 Ver 001 by 中本  M_仕入先参照部分をM_企業仕入先に変更
//  　　　　	: 2001/04/10 Ver 001 by 中本  支払区分=1(:現金)の仕入伝票は対象外とする
//  　　　　	: 2001/07/05 Ver 003 by 林田  @numShohizeiChoseiに0をｾｯﾄ
//  　　　　	: 2001/11/02 Revision 1.0.1 by 山村  支払日の計算の修正
//		: 2001/11/08 Revision 1.0.2 by 宮城  伝票番号のSORT(行番号のセット方法変更)
//		: 2001/11/21 Revision 2.0.2 by 宮城  店舗別集計の追加にともなう追加・変更
//		: 2002/01/23 Revision 2.0.3 by 宮城  対象期間の取得計算部修正
//		: 2002/03/08 Revision 2.0.4 by 宮城  対象期間の取得計算部修正
//		: 2002/11/05 Revision 2.0.5 by 山村  対象範囲のバグ修正およびｵｰﾊﾞｰﾌﾛｰのバグ修正
//		: 2006/04/13 Revision 6.4.13 by 安倍 対象となるデータ件数が多い場合に途中でデータ抽出が
//		:                                    できなくなっていた為クエリを改善
//		: 2006/09/12 Revision 6.9.12 by 安倍 前回残高の出力を削除に対応(ただしコメントアウト)
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

CREATE             PROCEDURE PK_支払通知書
	@SessionID varchar(20)						/* セッションＩＤ */
	,@WkTime varchar(19)						/* 作成日時 */
	,@WkTime_sq varchar(21)						/* 作成日時シングルクォート付き */
	,@KigyoCd int								/* 企業CD */
	,@ShimeYm varchar(7)						/* 締年月 */
	,@ShiiresakiData varchar(1600)				/* 仕入先CD（8）*/
	,@ShiiresakiData_Meisai varchar(1600)		/* 明細有りの仕入先CD（8）*/
	,@ShiiresakiData_Tenpo varchar(1600)		/* 店舗集計有りの仕入先CD（8）*/
	,@ShiiresakiCnt numeric(4,0)				/* 該当仕入先件数 */
	,@ShiiresakiCnt_Meisai numeric(4,0)			/* 該当仕入先（明細有り）件数 */
	,@ShiiresakiCnt_Tenpo numeric(4,0)			/* 該当仕入先（店舗有り）件数 */
AS
SET NoCount ON
DECLARE @numKigyoCd numeric(8,0)       		/* 企業CD */
DECLARE @vcrSessionID varchar(20)        	/* ｾｯｼｮﾝID */
DECLARE @vcrWkTime varchar(19)        		/* 作成日時 */
DECLARE @numShiiresakiCd numeric(8,0)       /* 仕入先CD */
DECLARE @numShiiresakiCd_SQL numeric(8,0)   /* 仕入先CD */
DECLARE @vcrYubinNo varchar(8)        		/* 郵便番号 */
DECLARE @vcrJusho1 varchar(50)        		/* 住所1行目 */
DECLARE @vcrJusho2 varchar(50)        		/* 住所2行目 */
DECLARE @vcrShiiresakiNm varchar(50)        /* 仕入先名称 */
DECLARE @vcrDaihyoshaNm varchar(50)        	/* 代表者名 */
DECLARE @numShime_Day numeric(2,0)        	/* 締日 */
DECLARE @numShiharaisite numeric(1,0)       /* 支払サイト */
DECLARE @numShiharai_Day numeric(2,0)       /* 支払日 */
DECLARE @vcrJusho1_Jisha varchar(50)        /* 自社住所1行目 */
DECLARE @vcrJusho2_Jisha varchar(50)        /* 自社住所2行目 */
DECLARE @vcrNm_Jisha varchar(50)        	/* 自社名称 */
DECLARE @vcrTel_Jisha varchar(13)			/* 自社電話番号 */

DECLARE @numZeinkaiZandaka numeric(10,0)	/* 前回残高 */
DECLARE @numShiharaigaku numeric(10,0)		/* 支払額 */
DECLARE @numShiiregaku numeric(10,0)		/* 仕入額 */
DECLARE @numShouhizeigaku numeric(10,0)		/* 消費税額 */
DECLARE @numZandaka numeric(10,0)			/* 当月買掛残高 */
DECLARE @numKigyoCd_WK numeric(8,0)       	/* 企業CD */
DECLARE @vcrSessionID_WK varchar(20)        /* ｾｯｼｮﾝID */
DECLARE @vcrWkTime_WK varchar(19)        	/* 作成日時 */
DECLARE @numShiiresakiCd_WK numeric(8,0)    /* 仕入先CD */
DECLARE @numGyoNo numeric(8,0)        		/* 行番号 */
DECLARE @vcrHiduke varchar(10)    			/* 日付 */
DECLARE @numDenpyoKbn numeric(1,0)       	/* 伝票区分 */
DECLARE @vcrDenpyoNo varchar(8)        		/* 伝票№ */
DECLARE @vcrTenpoNm varchar(50)        		/* 店舗名称 */

DECLARE @vcrShimebi varchar(10)    			/* 締日 */
DECLARE @dtmShimebi datetime    			/* 締日(date型) */
DECLARE @vcrShiharaibi varchar(10)    		/* 支払日 */
DECLARE @dtmShiharaibi datetime    			/* 支払日(date型) */

DECLARE @dtmShimebi_Before datetime    		/* 締日の1ヶ月前 */

DECLARE @numGetsumatsu numeric(2,0)    		/* 締日月末 */
SELECT @numGetsumatsu = 99

DECLARE @intMeisaiFlg int       			/* 明細有無フラグ */

DECLARE @agstrQuery nvarchar(4000)			/* SQL文 */
DECLARE @intIdx 			int				/* ループカウンタ */
DECLARE @intStart 			int				/* 開始文字位置 */
DECLARE @varWhere 			varchar(4000)	/* Where句 */

DECLARE @intIdx2 			int				/* ループカウンタ */
DECLARE @intPoorRow			int				/* 空行	*/							

DECLARE @numShohizeiChosei	numeric(8,0)	/* 消費税調整 */
DECLARE @vcrWkTime_Format	varchar(22)		/* 作成日時に''を付加したもの */	
DECLARE @intError			int				/* ｴﾗｰNO */
DECLARE @intKbn			int				/* 支払明細区分 */
DECLARE @SyohizeiGK			numeric(10,0)	/* 消費税合計 */		
DECLARE @numSyouhizeiKubun		int

SET @agstrQuery = 'DECLARE csrShiiresakiM CURSOR FOR ' + 
				  'SELECT VM_企業仕入先.仕入先CD,VM_企業仕入先.所在地郵便番号,VM_企業仕入先.所在地1,VM_企業仕入先.所在地2,' + 
				  'VM_企業仕入先.仕入先名称,VM_企業仕入先.代表者名,VM_企業仕入先.締日,VM_企業仕入先.支払日,' +  
				  'VM_企業仕入先.支払ｻｲﾄ,M_企業.所在地1,M_企業.所在地2,M_企業.企業名称,M_企業.電話番号 ' + 
				  'FROM VM_企業仕入先 INNER JOIN M_企業 ON VM_企業仕入先.企業CD = M_企業.企業CD ' + 
				  'WHERE (((M_企業.企業CD)=' + CONVERT(varchar,@KigyoCd) + ') AND '

/* Where句作成	*/
SET @intIdx = 0
SET @intStart = 1
SET @varWhere = NULL

SET @numShiiresakiCd_SQL=CONVERT(numeric,SUBSTRING(@ShiiresakiData,@intStart,8))			/* 仕入先CD取得 */
--SET @varWhere = '(VM_企業仕入先.仕入先CD =' + CONVERT(varchar,@numShiiresakiCd_SQL)
SET @varWhere = '(VM_企業仕入先.仕入先CD in (' + CONVERT(varchar,@numShiiresakiCd_SQL)
SET @intIdx = @intIdx + 1
SET @intStart =  @intStart + 8

WHILE @intIdx <= @ShiiresakiCnt

BEGIN
	SET @numShiiresakiCd_SQL=CONVERT(numeric,SUBSTRING(@ShiiresakiData,@intStart,8))		/* 仕入先CD取得 */
--	SET @varWhere = @varWhere + ' OR VM_企業仕入先.仕入先CD =' + CONVERT(varchar,@numShiiresakiCd_SQL)
	SET @varWhere = @varWhere + ',' + CONVERT(varchar,@numShiiresakiCd_SQL)
	SET	@intIdx = @intIdx + 1
	SET @intStart = @intStart + 8
END

--SET @agstrQuery = @agstrQuery +  @varWhere + '))'
SET @agstrQuery = @agstrQuery +  @varWhere + ')))'

EXEC(@agstrQuery)

/* カーソルのオープン */
OPEN csrShiiresakiM	

/* レコードデータの読込み */
FETCH NEXT FROM csrShiiresakiM 
      INTO	@numShiiresakiCd,
			@vcrYubinNo,
			@vcrJusho1,
			@vcrJusho2,
			@vcrShiiresakiNm,
			@vcrDaihyoshaNm,
			@numShime_Day,
			@numShiharai_Day,
			@numShiharaisite,
			@vcrJusho1_Jisha,
			@vcrJusho2_Jisha,
			@vcrNm_Jisha,
			@vcrTel_Jisha

/* 取得仕入先数が0の場合エラー */
IF @@FETCH_STATUS = -1 
	RETURN 100

/* トランザクション */
BEGIN TRANSACTION	

/* 取得仕入先数分繰り返す */
WHILE @@FETCH_STATUS <> -1
BEGIN
	/* S_買掛締Fの情報取得 */
	SET @numZeinkaiZandaka = NULL
	SELECT 
		@numZeinkaiZandaka = 前月買掛残高,
		@numShiiregaku = 当月仕入高,
		@numShouhizeigaku = 当月仕入消費税高,
		@numShiharaigaku = 当月支払高,
		@numZandaka = 当月買掛残高
	FROM 
		S_買掛締F
	WHERE
		企業CD = @KigyoCd  AND
		仕入先CD =  @numShiiresakiCd  AND
		買掛締年月日 = CONVERT(varchar,@ShimeYm + '/' + Right('00'+ CONVERT(varchar,@numShime_Day),2))

	/* WK_支払通知書HFに登録 */
	IF @numZeinkaiZandaka IS NOT NULL
	BEGIN
		/* 締日を求める */
		IF @numShime_Day = 99 	/* 月末の場合 */
			BEGIN
				SET @dtmShimebi = DATEADD(d,-1,DATEADD(m,1,CONVERT(datetime,@ShimeYm + '/01')))
				SET @vcrShimebi = CONVERT(varchar,DATEPART(yyyy,@dtmShimebi)) + '/' + 
								  Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi)),2) + '/' + 
								  Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi)),2)
			END
		ELSE /* 月末以外の場合 */
			SET @vcrShimebi = @ShimeYm + '/' + Right('00'+ CONVERT(varchar,@numShime_Day),2)

	/* 支払日を求める  */
		IF @numShiharai_Day = 99 	/* 月末の場合 */
				SET @dtmShiharaibi = DATEADD(d,-1,DATEADD(m,1+@numShiharaisite,CONVERT(datetime,@ShimeYm + '/01')))
		ELSE	/* 月末以外の場合 */
				SET @dtmShiharaibi = DATEADD(m,@numShiharaisite,CONVERT(datetime,@ShimeYm + '/' + Right('00'+ CONVERT(varchar,@numShiharai_Day),2)))

		SET @vcrShiharaibi = CONVERT(varchar,DATEPART(yyyy,@dtmShiharaibi)) + '/' + 
						  Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShiharaibi)),2) + '/' + 
						  Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShiharaibi)),2)

		SET @intError = 0

		INSERT INTO WK_支払通知書HF(
			企業CD,SESSIONID,作成日時,
			仕入先CD,郵便番号,住所1行目,住所2行目,仕入先名称,代表者名,
			締日,支払日,
			前回残高,支払額,仕入額,消費税額,仕入合計額,今回支払額,
			自社住所1,自社住所2,自社名称,自社TEL
		)VALUES(
			@KigyoCd,@SessionID,@WkTime,
			@numShiiresakiCd,@vcrYubinNo,@vcrJusho1,@vcrJusho2,@vcrShiiresakiNm,@vcrDaihyoshaNm,
			@vcrShimebi,@vcrShiharaibi,
/*			@numZeinkaiZandaka,@numShiharaigaku,@numShiiregaku,@numShouhizeigaku,(@numShiiregaku + @numShouhizeigaku),@numZandaka,
*/			0,@numShiharaigaku,@numShiiregaku,@numShouhizeigaku,(@numShiiregaku + @numShouhizeigaku),@numZandaka,
			@vcrJusho1_Jisha,@vcrJusho2_Jisha,@vcrNm_Jisha,@vcrTel_Jisha
		)

		/*------------------------------------------------------------------------*/
		/* 		    		    WK_支払通知書MF作成 			   		          */
		/*------------------------------------------------------------------------*/
		/* 明細有りか？@ShiiresakiCnt_Meisaiが 0以上の場合は有りの仕入先が存在する*/
		SET @intMeisaiFlg = 0
		SET @intKbn = 1
		IF @ShiiresakiCnt_Meisai <> -1 
		BEGIN
			SET @intIdx = 0
			SET @intStart = 1
			set @intError = 101

			WHILE ((@intIdx <= @ShiiresakiCnt_Meisai) AND (@intMeisaiFlg = 0))
			BEGIN
				IF @numShiiresakiCd = CONVERT(numeric,SUBSTRING(@ShiiresakiData_Meisai,@intStart,8))		/* 仕入先CD取得 */
					SET @intMeisaiFlg = 1
				SET @intKbn = 0
				SET	@intIdx = @intIdx + 1
				SET @intStart = @intStart + 8
			END
		END

		/* 店舗集計細有りか？@ShiiresakiCnt_Tenpoが 0以上の場合は有りの仕入先が存在する */
		IF @ShiiresakiCnt_Tenpo <> -1 
		BEGIN
			SET @intIdx = 0	
			SET @intStart = 1	
			set @intError = 102
			WHILE ((@intIdx <= @ShiiresakiCnt_Tenpo) AND (@intMeisaiFlg = 0))
			BEGIN
				IF @numShiiresakiCd = CONVERT(numeric,SUBSTRING(@ShiiresakiData_Tenpo,@intStart,8))		/* 仕入先CD取得 */
					SET @intMeisaiFlg = 2
				SET @intKbn = 2

				SET	@intIdx = @intIdx + 1
				SET @intStart = @intStart + 8
			END
		END

		/*---企業仕入先マスタの支払通知書明細区分の変更 2001/11/21 miyagi---*/
		SET @intError = 0
		UPDATE 
			M_企業仕入先
		SET 
			支払通知書明細区分 = @intKbn
		WHERE
			企業CD = CONVERT(varchar,@KigyoCd) AND   
			仕入先CD =  CONVERT(varchar,@numShiiresakiCd) 

		SET @intError = @@error 
		IF @intError <> 0 GOTO ERROR_ROLLBACK

		IF @intMeisaiFlg = 1 
		BEGIN
			/* 締日の1ヶ月前をセット 2002/01/23 修正 miyagi*/
			SET @dtmShimebi_Before = dateadd(d,-1,dateadd(m,-1,dateadd(d,1,@vcrShimebi)))  /* 締日の1ヶ月前 */

/* del-sta 2006/09/12 by Abe */
				/*-------------------------------------*/
			/* 支払額を取得しWK_支払通知書MFに登録        */
			/* 支払いフラグ=0,店舗CD=0			        */
			/*-------------------------------------*/
/*
			SET @intError = 0

			INSERT INTO WK_支払通知書MF(企業CD,SESSIONID,作成日時,仕入先CD,店舗CD,行番号,支払フラグ,日付,伝票区分,伝票番号,金額)  
			SELECT 
				企業CD,@SessionID,@WkTime,仕入先CD,0,0,0,支払日,0,伝票番号,伝票合計金額 
			FROM 
				K_支払伝票HF
			WHERE 
				企業CD = CONVERT(varchar,@KigyoCd) AND 
				仕入先CD = CONVERT(varchar,@numShiiresakiCd) AND
				支払日 > (CONVERT(varchar,DATEPART(yyyy,@dtmShimebi_Before)) + '/' + 
						 Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi_Before)),2) + '/' + 
						 Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi_Before)),2))  AND 
				支払日 <= (@vcrShimebi)
			
			SET @intError = @@error 
			IF @intError <> 0 GOTO ERROR_ROLLBACK
*/
/* del-end 2006/09/12 by Abe */

			/*----------------------------------------*/
			/* 仕入金額を取得しWK_支払通知書MFに登録 	    */
			/* 支払いフラグ=1・行番号に企業伝票番号を入れてソートに使用   */
			/*----------------------------------------*/
			SET @intError = 0

			INSERT INTO WK_支払通知書MF(企業CD,SESSIONID,作成日時,仕入先CD,行番号,支払フラグ,日付,伝票区分,
										伝票番号,店舗CD,店舗名称,区分,金額,消費税計算区分,消費税)  
			SELECT 
				S_仕入伝票HF.企業CD, 
				@SessionID, 
				@WkTime, 
				S_仕入伝票HF.仕入先CD, 
				S_仕入伝票HF.企業伝票番号, 
				1,
				S_仕入伝票HF.精算仕入日,
				1, 
				S_仕入伝票HF.企業伝票番号,
				M_店舗.店舗CD, 
				M_店舗.店舗名称, 
				S_仕入伝票HF.伝票区分, 
				CASE 
					WHEN S_仕入伝票HF.伝票区分 = 1 THEN S_仕入伝票HF.伝票合計金額 * -1 
					ELSE S_仕入伝票HF.伝票合計金額 
				END,
				VM_企業仕入先.消費税計算区分,
				
				CASE 
					WHEN S_仕入伝票HF.伝票区分 = 1 THEN CONVERT(varchar,S_仕入伝票HF.伝票外税消費税金額 * -1) 
					ELSE CONVERT(varchar,S_仕入伝票HF.伝票外税消費税金額) 
				END
			FROM 
				(S_仕入伝票HF INNER JOIN M_店舗 ON (S_仕入伝票HF.企業CD = M_店舗.企業CD) AND 
				(S_仕入伝票HF.店舗CD = M_店舗.店舗CD)) INNER JOIN VM_企業仕入先 ON 
				(S_仕入伝票HF.企業CD = VM_企業仕入先.企業CD AND S_仕入伝票HF.仕入先CD = VM_企業仕入先.仕入先CD)
			WHERE 
				S_仕入伝票HF.企業CD = CONVERT(varchar,@KigyoCd) AND 
				S_仕入伝票HF.仕入先CD = CONVERT(varchar,@numShiiresakiCd) AND
				S_仕入伝票HF.精算仕入日 > (CONVERT(varchar,DATEPART(yyyy,@dtmShimebi_Before)) + '/' + 
						 Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi_Before)),2) + '/' + 
						 Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi_Before)),2))  AND 
				S_仕入伝票HF.精算仕入日 <= (@vcrShimebi) AND
				S_仕入伝票HF.伝票区分 <> 2 AND
				S_仕入伝票HF.支払区分 <> 1
			
			SET @intError = @@error 
			IF @intError <> 0 GOTO ERROR_ROLLBACK

			/*----------------------------------------------------*/
			/*  日計、支払額をWK_支払通知書MFに登録 			     */
			/*  店舗CD=9999,行番号=9999,支払いフラグ=伝票区分		     */
			/*----------------------------------------------------*/
			SET @intError = 0
			INSERT INTO WK_支払通知書MF(企業CD,SESSIONID,作成日時,仕入先CD,店舗CD,行番号,支払フラグ,日付,伝票区分,
										伝票番号,金額,消費税計算区分,消費税)  
			SELECT 
				企業CD, SESSIONID, 作成日時, 仕入先CD,
				9999, 9999,伝票区分,
				 日付, 伝票区分, 
				CASE
					WHEN 伝票区分 = 0 THEN '支払額'
					WHEN 伝票区分 = 1 THEN '日　計'
				END
				, CONVERT(varchar,Sum(CONVERT(numeric,金額))), 消費税計算区分,CONVERT(varchar,Sum(CONVERT(numeric,消費税)))
			FROM 
				WK_支払通知書MF
			WHERE 
				企業CD = CONVERT(varchar,@KigyoCd) AND 
				SESSIONID = @SessionID AND
				作成日時 = @WkTime AND
				仕入先CD = CONVERT(varchar,@numShiiresakiCd) AND
				日付 > (CONVERT(varchar,DATEPART(yyyy,@dtmShimebi_Before)) + '/' + 
						 Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi_Before)),2) + '/' + 
						 Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi_Before)),2))  AND 
				日付 <= (@vcrShimebi)
/* add-sta 2006/09/12 by Abe */
/* 支払額は表示しないので伝票区分=1で絞込 */
				and 伝票区分 = 1
/* add-end 2006/09/12 by Abe */
			GROUP BY 
				企業CD, SESSIONID, 作成日時, 仕入先CD, 日付, 伝票区分, 消費税計算区分
			
			SET @intError = @@error 
			IF @intError <> 0 GOTO ERROR_ROLLBACK

			/*----------------------------------------------------*/
			/* 仕入合計の消費税に消費税調整分を加算　　　         */
			/*----------------------------------------------------*/
			/* S_仕入伝票HFより伝票外税消費税金額を取得 */
			SET @intError = 0
			SET @numShohizeiChosei=0

/* del-sta 2006/09/26 by Abe */
/*
			SELECT 
				@numShohizeiChosei = Sum(S_仕入伝票HF.伝票外税消費税金額)
			FROM 
				(S_仕入伝票HF  INNER JOIN VM_企業仕入先 ON 
				S_仕入伝票HF.企業CD = VM_企業仕入先.企業CD AND S_仕入伝票HF.仕入先CD = VM_企業仕入先.仕入先CD)
			WHERE 
				S_仕入伝票HF.企業CD = CONVERT(varchar,@KigyoCd) AND 
				S_仕入伝票HF.仕入先CD = CONVERT(varchar,@numShiiresakiCd) AND
				S_仕入伝票HF.精算仕入日 > (CONVERT(varchar,DATEPART(yyyy,@dtmShimebi_Before)) + '/' + 
						 Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi_Before)),2) + '/' + 
						 Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi_Before)),2))  AND 
				S_仕入伝票HF.精算仕入日 <= (@vcrShimebi) AND
 				S_仕入伝票HF.伝票区分 = 2 AND
				S_仕入伝票HF.支払区分 <> 1
			GROUP BY 
				S_仕入伝票HF.企業CD, S_仕入伝票HF.仕入先CD

			SET @intError = @@error 
			IF @intError <> 0 GOTO ERROR_ROLLBACK
*/
/* del-end 2006/09/26 by Abe */

			/*----------------------------------------------------*/
			/* 仕入合計、支払合計をWK_支払通知書MFに登録         		     */
			/* 店舗CD=9999,行番号=9999,日付=9999/99/99,支払いフラグ=0or1*/
			/*----------------------------------------------------*/
			SET @intError = 0
			INSERT INTO WK_支払通知書MF(企業CD,SESSIONID,作成日時,仕入先CD,店舗CD,行番号,支払フラグ,日付,伝票区分,
										伝票番号,金額,消費税計算区分,消費税)  
			SELECT 
				企業CD, SESSIONID, 作成日時, 仕入先CD,
				9999, 8888,
				CASE 
					WHEN 伝票番号 = '支払額' THEN  0
					WHEN 伝票番号 = '日　計' THEN  1
				END,
				 '9999/99/99', 伝票区分, 
				CASE 
					WHEN 伝票番号 = '支払額' THEN '支払合計' 
					WHEN 伝票番号 = '日　計' THEN '仕入合計'
				END
				, 
				CONVERT(varchar,Sum(CONVERT(numeric,金額))), 消費税計算区分,CONVERT(varchar,Sum(CONVERT(numeric,消費税)) + @numShohizeiChosei)
			FROM 
				WK_支払通知書MF
			WHERE
				企業CD = CONVERT(varchar,@KigyoCd) AND 
				SESSIONID = @SessionID AND
				作成日時 = @WkTime AND
				仕入先CD = CONVERT(varchar,@numShiiresakiCd) AND
				日付 > (CONVERT(varchar,DATEPART(yyyy,@dtmShimebi_Before)) + '/' + 
						 Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi_Before)),2) + '/' + 
						 Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi_Before)),2))  AND 
				日付 <= (@vcrShimebi) AND
				(伝票番号 = '支払額' OR 伝票番号 = '日　計') 
			GROUP BY 
				企業CD, SESSIONID, 作成日時, 仕入先CD, 伝票区分, 伝票番号, 消費税計算区分

			SET @intError = @@error 
			IF @intError <> 0 GOTO ERROR_ROLLBACK

/* del-sta 2006/09/12 by Abe */
			/*----------------------------------------------------*/
			/* WK_支払通知書HFの前回残高をWK_支払通知書MFに登録   */
			/* 店舗CD=0,行番号=0,支払いフラグ=0				*/
			/*----------------------------------------------------*/
/*
			SET @intError = 0
			INSERT INTO WK_支払通知書MF(企業CD,SESSIONID,作成日時,仕入先CD,店舗CD,行番号,支払フラグ,日付,伝票区分,
										伝票番号,消費税計算区分,消費税)  
			VALUES(
				@KigyoCd,@SessionID,@WkTime,@numShiiresakiCd,0,0,0,'0000/00/00', 0, '0', 0,'前回残高')

			SET @intError = @@error 
			IF @intError <> 0 GOTO ERROR_ROLLBACK
*/
/* del-end 2006/09/12 by Abe */

		END 
	end
	/*------------------------------------------------------------------------*/
	/* 		　   		店舗集計明細				 	 		          */
	/* 				2001/11/20 宮城 							*/
	/*------------------------------------------------------------------------*/
	IF @intMeisaiFlg = 2
	BEGIN
		/* 締日の1ヶ月前をセット 2002/01/23 修正 miyagi*/
		SET @dtmShimebi_Before = dateadd(d,-1,dateadd(m,-1,dateadd(d,1,@vcrShimebi)))  /* 締日の1ヶ月前 */
	
/* del-sta 2006/09/12 by Abe */
		/*-------------------------------------*/
		/* 支払額を取得しWK_支払通知書MFに登録 */
		/* 支払いフラグ=0,店舗CD=0			        */
		/*-------------------------------------*/
/*
		SET @intError = 0
		INSERT INTO WK_支払通知書MF(企業CD,SESSIONID,作成日時,仕入先CD,店舗CD,行番号,支払フラグ,日付,伝票区分,伝票番号,金額)  
		SELECT 
			企業CD,@SessionID,@WkTime,仕入先CD,0,0,0,支払日,0,伝票番号,伝票合計金額 
		FROM 
			K_支払伝票HF
		WHERE 
			企業CD = CONVERT(varchar,@KigyoCd) AND 
			仕入先CD = CONVERT(varchar,@numShiiresakiCd) AND
			支払日 > (CONVERT(varchar,DATEPART(yyyy,@dtmShimebi_Before)) + '/' + 
					 Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi_Before)),2) + '/' + 
					 Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi_Before)),2))  AND 
			支払日 <= (@vcrShimebi)
		
		SET @intError = @@error 
		IF @intError <> 0 GOTO ERROR_ROLLBACK
*/
/* del-end 2006/09/12 by Abe */
		
		/*-------------------------------------------------------*/
		/* 仕入店舗別集計金額を取得しWK_支払通知書MFに登録  		*/
		/* 支払いフラグ=1,日付=1111/11/11,消費税は無条件に表示する 	        */
		/*-------------------------------------------------------*/
		SET @intError = 0
		INSERT INTO WK_支払通知書MF(企業CD,SESSIONID,作成日時,仕入先CD,行番号,支払フラグ,日付,伝票区分,
									伝票番号,店舗CD,店舗名称,区分,金額,消費税計算区分,消費税)  
		SELECT 企業CD,@SessionID,@WkTime,仕入先CD,0,1,'1111/11/11',1
			,0,店舗CD,店舗名称,0,SUM(合計金額),消費税計算区分,CONVERT(varchar,SUM(消費税))
		FROM(
		SELECT 
			S_仕入伝票HF.企業CD,S_仕入伝票HF.仕入先CD,M_店舗.店舗CD, M_店舗.店舗名称, 
			CASE 
				WHEN S_仕入伝票HF.伝票区分 = 1 THEN SUM(S_仕入伝票HF.伝票合計金額 * -1) 
				ELSE SUM(S_仕入伝票HF.伝票合計金額)  
			END AS 合計金額
			,消費税計算区分,
			CASE 
				WHEN S_仕入伝票HF.伝票区分 = 1 THEN SUM(S_仕入伝票HF.伝票外税消費税金額 * -1) 
				ELSE SUM(S_仕入伝票HF.伝票外税消費税金額) 
			END AS 消費税
		FROM 
			(S_仕入伝票HF INNER JOIN M_店舗 ON (S_仕入伝票HF.企業CD = M_店舗.企業CD) AND 
			(S_仕入伝票HF.店舗CD = M_店舗.店舗CD)) INNER JOIN VM_企業仕入先 ON 
			(S_仕入伝票HF.企業CD = VM_企業仕入先.企業CD AND S_仕入伝票HF.仕入先CD = VM_企業仕入先.仕入先CD)
		WHERE 
			S_仕入伝票HF.企業CD = CONVERT(varchar,@KigyoCd) AND 
			S_仕入伝票HF.仕入先CD = CONVERT(varchar,@numShiiresakiCd) AND
			S_仕入伝票HF.精算仕入日 > (CONVERT(varchar,DATEPART(yyyy,@dtmShimebi_Before)) + '/' + 
					 Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi_Before)),2) + '/' + 
					 Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi_Before)),2))  AND 
			S_仕入伝票HF.精算仕入日 <= (@vcrShimebi) AND 
			S_仕入伝票HF.支払区分 <> 1
/* add-sta 2006/09/26 by Abe */
			and S_仕入伝票HF.伝票区分 <> 2
/* add-end 2006/09/26 by Abe */
		GROUP BY 
			S_仕入伝票HF.企業CD, S_仕入伝票HF.仕入先CD, S_仕入伝票HF.伝票区分,
			M_店舗.店舗CD, M_店舗.店舗名称,消費税計算区分)  AS TBL 
		GROUP BY 店舗CD,企業CD,仕入先CD,店舗CD,店舗名称,消費税計算区分
		
		SET @intError = @@error 
		IF @intError <> 0 GOTO ERROR_ROLLBACK

/* del-sta 2006/09/12 by 安倍 */
		/*----------------------------------------------------*/
		/*  日計、支払額をWK_支払通知書MFに登録 			     */
		/*  店舗CD=9999,行番号=9999,支払いフラグ=伝票区分		     */
		/*----------------------------------------------------*/
/*
		SET @intError = 0
		INSERT INTO WK_支払通知書MF(企業CD,SESSIONID,作成日時,仕入先CD,店舗CD,行番号,支払フラグ,日付,伝票区分,
									伝票番号,金額,消費税計算区分,消費税)  
		SELECT 
			企業CD, SESSIONID, 作成日時, 仕入先CD,
			9999, 9999,0,日付, 0,  '支払額'
			, CONVERT(varchar,Sum(CONVERT(numeric,金額))), 消費税計算区分,CONVERT(varchar,Sum(CONVERT(numeric,消費税)))
		FROM 
			WK_支払通知書MF
		WHERE 
			企業CD = CONVERT(varchar,@KigyoCd) AND 
			SESSIONID = @SessionID AND
			作成日時 = @WkTime AND
			仕入先CD = CONVERT(varchar,@numShiiresakiCd) AND
			日付 > (CONVERT(varchar,DATEPART(yyyy,@dtmShimebi_Before)) + '/' + 
					 Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi_Before)),2) + '/' + 
					 Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi_Before)),2))  AND 
			日付 <= (@vcrShimebi) AND 伝票区分 = 0
		GROUP BY 
			企業CD, SESSIONID, 作成日時, 仕入先CD, 日付, 消費税計算区分
		
		SET @intError = @@error 
		IF @intError <> 0 GOTO ERROR_ROLLBACK
*/
/* del-end 2006/09/12 by Abe */

		/*----------------------------------------------------*/
		/* 仕入合計の消費税に消費税調整分を加算　　			     */
		/*----------------------------------------------------*/
		/* S_仕入伝票HFより伝票外税消費税金額を取得 */
		SET @intError = 0
		SET @numShohizeiChosei=0

/* del-sta 2006/09/26 by Abe */
/*
		SELECT 
			@numShohizeiChosei = Sum(S_仕入伝票HF.伝票外税消費税金額)
		FROM 
			(S_仕入伝票HF  INNER JOIN VM_企業仕入先 ON 
			S_仕入伝票HF.企業CD = VM_企業仕入先.企業CD AND S_仕入伝票HF.仕入先CD = VM_企業仕入先.仕入先CD)
		WHERE 
			S_仕入伝票HF.企業CD = CONVERT(varchar,@KigyoCd) AND 
			S_仕入伝票HF.仕入先CD = CONVERT(varchar,@numShiiresakiCd) AND
			S_仕入伝票HF.精算仕入日 > (CONVERT(varchar,DATEPART(yyyy,@dtmShimebi_Before)) + '/' + 
					 Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi_Before)),2) + '/' + 
					 Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi_Before)),2))  AND 
			S_仕入伝票HF.精算仕入日 <= (@vcrShimebi) AND
			S_仕入伝票HF.伝票区分 = 2 AND
			S_仕入伝票HF.支払区分 <> 1
		GROUP BY 
			S_仕入伝票HF.企業CD, S_仕入伝票HF.仕入先CD

		SET @intError = @@error 
		IF @intError <> 0 GOTO ERROR_ROLLBACK
*/
/* del-end 2006/09/26 by Abe */

		/*----------------------------------------------------*/
		/* 消費税計算区分取得						  */
		/*----------------------------------------------------*/
		SET @intError = 0
		SET @numSyouhizeiKubun=0
		SELECT 
			@numSyouhizeiKubun = VM_企業仕入先.消費税計算区分
		FROM 
			VM_企業仕入先
		WHERE 
			VM_企業仕入先.企業CD = CONVERT(varchar,@KigyoCd) AND 
			VM_企業仕入先.仕入先CD = CONVERT(varchar,@numShiiresakiCd)
		SET @intError = @@error 
		IF @intError <> 0 GOTO ERROR_ROLLBACK

		/*----------------------------------------------------*/
		/* 仕入合計、支払合計をWK_支払通知書MFに登録        		    */
		/* 支払フラグでｸﾞﾙｰﾌﾟ化(支払=1,仕入=0)し、集計値と見出しセット	    */
		/*----------------------------------------------------*/
		SET @intError = 0
		INSERT INTO WK_支払通知書MF(企業CD,SESSIONID,作成日時,仕入先CD,店舗CD,行番号,支払フラグ,日付,伝票区分,
									伝票番号,金額,消費税計算区分,消費税)  
		SELECT 
			企業CD, SESSIONID, 作成日時, 仕入先CD,
			9999, 9999,
			CASE 
				WHEN 支払フラグ = 0 THEN  0
				WHEN 支払フラグ = 1 THEN  1
			END,
			 '9999/99/99', 伝票区分, 
			CASE 
				WHEN 支払フラグ = 0 THEN '支払合計' 
				WHEN 支払フラグ = 1 THEN '仕入合計'
			END
			,CONVERT(varchar,Sum(CONVERT(numeric,金額))),@numSyouhizeiKubun ,CONVERT(varchar,Sum(CONVERT(numeric,消費税)))
		FROM 
			WK_支払通知書MF
		WHERE
			企業CD = CONVERT(varchar,@KigyoCd) AND 
			SESSIONID = @SessionID AND
			作成日時 = @WkTime AND
			仕入先CD = CONVERT(varchar,@numShiiresakiCd) AND
			((日付 > CONVERT(varchar,DATEPART(yyyy,@dtmShimebi_Before)) + '/' + 
					 Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi_Before)),2) + '/' + 
					 Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi_Before)),2)  AND 
			日付 <= (@vcrShimebi)  AND 伝票番号='支払額') OR 日付 = '1111/11/11') 
		GROUP BY 
			企業CD, SESSIONID, 作成日時, 仕入先CD, 伝票区分, 支払フラグ,消費税計算区分

		SET @intError = @@error 
		IF @intError <> 0 GOTO ERROR_ROLLBACK
		
/* del-sta 2006/09/12 by Abe */
		/*----------------------------------------------------*/
		/* WK_支払通知書HFの前回残高をWK_支払通知書MFに登録   */
		/* 支払いフラグ=0,店舗CD=0,行番号=0     	        */
		/*----------------------------------------------------*/
/*
		SET @intError = 0
		INSERT INTO WK_支払通知書MF(企業CD,SESSIONID,作成日時,仕入先CD,店舗CD,行番号,支払フラグ,日付,伝票区分,
									伝票番号,消費税計算区分,消費税)  
		VALUES(
			@KigyoCd,@SessionID,@WkTime,@numShiiresakiCd,0,0,0,'0000/00/00', 0, '0', 0,'前回残高')

		SET @intError = @@error 
		IF @intError <> 0 GOTO ERROR_ROLLBACK
*/
/* del-end 2006/09/12 by Abe */
	END

	/*------------------------------------------------------------------------*/
	/* 		　   		 明細無しの仕入先は空行を32行追加 	 		          */
	/*------------------------------------------------------------------------*/
	IF @intMeisaiFlg = 0
	BEGIN
		SET @intIdx2 = 1
		WHILE @intIdx2 <= 32
		BEGIN
			SET @intError = 0
			INSERT INTO WK_支払通知書MF(企業CD,SESSIONID,作成日時,仕入先CD,店舗CD,行番号,支払フラグ,日付,伝票区分,伝票番号)  
			VALUES(
				@KigyoCd,@SessionID,@WkTime,@numShiiresakiCd,9999,@intIdx2,2,'0000/00/00', 9, '0'
			)
			SET	@intIdx2 = @intIdx2 + 1

			SET @intError = @@error 
			IF @intError <> 0 GOTO ERROR_ROLLBACK
		END
	END
		
	/* レコードデータの読込み */
	FETCH NEXT FROM csrShiiresakiM 
		INTO	@numShiiresakiCd,
				@vcrYubinNo,
				@vcrJusho1,
				@vcrJusho2,
				@vcrShiiresakiNm,
				@vcrDaihyoshaNm,
				@numShime_Day,
				@numShiharai_Day,
				@numShiharaisite,
				@vcrJusho1_Jisha,
				@vcrJusho2_Jisha,
				@vcrNm_Jisha,
				@vcrTel_Jisha
END	

/* カーソルを閉じる */
Close csrShiiresakiM
	
/* カーソルを削除 */
DEALLOCATE csrShiiresakiM

/*------------------------------------------------------------------------*/
/* 		   		 明細有りの仕入先の行数を（32＊X）行にする 		          */
/*				店舗集計明細の行数にも空行を追加		 2001/11/20 宮城    */
/*------------------------------------------------------------------------*/
IF  @ShiiresakiCnt_Meisai <> -1 OR @ShiiresakiCnt_Tenpo <> -1
BEGIN
	SET @agstrQuery = NULL
	SET @agstrQuery = 'DECLARE csrMF CURSOR FOR ' + 
					  'SELECT 企業CD,SESSIONID,作成日時,仕入先CD,行番号,日付,伝票区分,伝票番号 ' + 
					  'FROM WK_支払通知書MF ' + 
					  'WHERE 企業CD = ' + CONVERT(varchar,@KigyoCd) + ' AND ' +  
					  'SESSIONID = ' + @SessionID  + ' AND ' +
					  '作成日時 = ' + @WkTime_sq  + ' AND ' 
	
	/* Where句作成	*/
	SET @intIdx = 0
	SET @intStart = 1
	/*-------------2001/11/20変更 宮城 START------------ */
	SET @varWhere = NULL
	IF @ShiiresakiCnt_Meisai <> -1
	BEGIN
		SET @numShiiresakiCd_SQL=CONVERT(numeric,SUBSTRING(@ShiiresakiData_Meisai,@intStart,8))			/* 仕入先CD取得 */
		SET @varWhere = '(仕入先CD =' + CONVERT(varchar,@numShiiresakiCd_SQL)
		SET @intIdx = @intIdx + 1
		SET @intStart =  @intStart + 8
		
		WHILE @intIdx <= @ShiiresakiCnt_Meisai
		BEGIN
			SET @numShiiresakiCd_SQL=CONVERT(numeric,SUBSTRING(@ShiiresakiData_Meisai,@intStart,8))		/* 仕入先CD取得 */
			SET @varWhere = @varWhere + ' OR 仕入先CD =' + CONVERT(varchar,@numShiiresakiCd_SQL)
			SET	@intIdx = @intIdx + 1
			SET @intStart = @intStart + 8
		END
		IF  @ShiiresakiCnt_Tenpo <> -1
		BEGIN
			SET @intIdx = 0
			SET @intStart = 1
			WHILE @intIdx <= @ShiiresakiCnt_Tenpo
			BEGIN
				SET @numShiiresakiCd_SQL=CONVERT(numeric,SUBSTRING(@ShiiresakiData_Tenpo,@intStart,8))		/* 仕入先CD取得 */
				SET @varWhere = @varWhere + ' OR 仕入先CD =' + CONVERT(varchar,@numShiiresakiCd_SQL)
				SET	@intIdx = @intIdx + 1
				SET @intStart = @intStart + 8
			END
		END
	END 
	IF @ShiiresakiCnt_Meisai = - 1  
	BEGIN
		IF @ShiiresakiCnt_Tenpo <> -1
		BEGIN
			SET @numShiiresakiCd_SQL=CONVERT(numeric,SUBSTRING(@ShiiresakiData_Tenpo,@intStart,8))			/* 仕入先CD取得 */
			SET @varWhere = '(仕入先CD =' + CONVERT(varchar,@numShiiresakiCd_SQL)
			SET @intIdx = @intIdx + 1
			SET @intStart =  @intStart + 8
			
			WHILE @intIdx <= @ShiiresakiCnt_Tenpo
			BEGIN
				SET @numShiiresakiCd_SQL=CONVERT(numeric,SUBSTRING(@ShiiresakiData_Tenpo,@intStart,8))		/* 仕入先CD取得 */
				SET @varWhere = @varWhere + ' OR 仕入先CD =' + CONVERT(varchar,@numShiiresakiCd_SQL)
				SET	@intIdx = @intIdx + 1
				SET @intStart = @intStart + 8
			END
		END
	END
	/*-------------2001/11/20変更 宮城  END------------ */
	SET @agstrQuery = @agstrQuery +  @varWhere + ') ' + ' ORDER BY 企業CD,SESSIONID,作成日時,仕入先CD,日付,行番号,伝票区分,伝票番号'	

	EXEC(@agstrQuery)

	/* カーソルのオープン */
	OPEN csrMF	

	/* レコードデータの読込み */
	SET @intError = 0 
	FETCH NEXT FROM csrMF 
		INTO	@numKigyoCd,
				@vcrSessionID,
				@vcrWkTime,
				@numShiiresakiCd,
				@numGyoNo,
				@vcrHiduke,
				@numDenpyoKbn,
				@vcrDenpyoNo

	/* 取得仕入先数が0の場合エラー */
	IF @@FETCH_STATUS = -1 GOTO ERROR_ROLLBACK

	/* 取得仕入先数分繰り返す */
	WHILE @@FETCH_STATUS <> -1
	BEGIN
		SET @numKigyoCd_WK = @numKigyoCd 
		SET @vcrSessionID_WK = @vcrSessionID
		SET @vcrWkTime_WK = @vcrWkTime
		SET @numShiiresakiCd_WK = @numShiiresakiCd 
		SET @intIdx2 = 1
		SET @intPoorRow = 0

		/* 存在する行に行番号を更新 */
		WHILE   @numKigyoCd_WK = @numKigyoCd AND
			  @vcrSessionID_WK = @vcrSessionID AND
			  @vcrWkTime_WK = @vcrWkTime AND
			  @numShiiresakiCd_WK = @numShiiresakiCd  AND
			  @@FETCH_STATUS <> -1	 
		BEGIN
			SET @numKigyoCd_WK = @numKigyoCd 
			SET @vcrSessionID_WK = @vcrSessionID
			SET @vcrWkTime_WK = @vcrWkTime
			SET @numShiiresakiCd_WK = @numShiiresakiCd 
			/*---------2001/11/08 MIYAGI------------
			IF ISNUMERIC(@numGyoNo) <> 9999
			BEGIN
				SET @intError = 0 
				UPDATE 
					WK_支払通知書MF 
				SET 
					行番号 = @intIdx2
				WHERE
					企業CD = @numKigyoCd AND   
					SESSIONID = @SessionID AND
					作成日時 = @WkTime AND
					仕入先CD = @numShiiresakiCd AND
		 			日付 = @vcrHiduke AND
					伝票区分 = @numDenpyoKbn AND
		 			伝票番号 = @vcrDenpyoNo
			
				SET @intError = @@error 
				IF @intError <> 0 GOTO ERROR_ROLLBACK
			
			ELSE
				SET @intError = 0 
				UPDATE 
					WK_支払通知書MF 
				SET 
					行番号 = 9999
				WHERE
					企業CD = @numKigyoCd AND   
					SESSIONID = @SessionID AND
					作成日時 = @WkTime AND
					仕入先CD = @numShiiresakiCd AND
		 			日付 = @vcrHiduke AND
					伝票区分 = @numDenpyoKbn AND
		 			伝票番号 = @vcrDenpyoNo
			
				SET @intError = @@error 
				IF @intError <> 0 GOTO ERROR_ROLLBACK
			END
			-------------- END --------------
			SET @intError = 0 
			UPDATE 
				WK_支払通知書MF 
			SET 
				行番号 = @intIdx2
			WHERE
				企業CD = @numKigyoCd AND   
				SESSIONID = @SessionID AND
				作成日時 = @WkTime AND
				仕入先CD = @numShiiresakiCd AND
	 			日付 = @vcrHiduke AND
				伝票区分 = @numDenpyoKbn AND
	 			伝票番号 = @vcrDenpyoNo
		
			SET @intError = @@error 
			IF @intError <> 0 GOTO ERROR_ROLLBACK*/

			FETCH NEXT FROM csrMF 
			INTO	@numKigyoCd,
					@vcrSessionID,
					@vcrWkTime,
					@numShiiresakiCd,
					@numGyoNo,
					@vcrHiduke,
					@numDenpyoKbn,
					@vcrDenpyoNo
			SET @intIdx2 = @intIdx2 + 1
		END

		/* 32の倍数になるよう空行を登録 */
		SET @intIdx2 = @intIdx2 - 1
		IF 32 - (@intIdx2 - (@intIdx2/32) * 32) <> 32 
		BEGIN
			SET @intPoorRow = 32 - (@intIdx2 - (@intIdx2/32) * 32) + @intIdx2
			SET @intIdx2 = @intIdx2 + 1
			WHILE @intIdx2 <= @intPoorRow
			BEGIN
				SET @intError = 0 
				INSERT INTO WK_支払通知書MF(企業CD,SESSIONID,作成日時,仕入先CD,店舗CD,行番号,支払フラグ,日付,伝票区分,伝票番号)  
				VALUES(
					@numKigyoCd_WK,@vcrSessionID_WK,@vcrWkTime_WK,@numShiiresakiCd_WK,9999,@intIdx2,2,'0000/00/00', 9, '0'
				)
				SET	@intIdx2 = @intIdx2 + 1
	
				SET @intError = @@error 
				IF @intError <> 0 GOTO ERROR_ROLLBACK
			END 
		END
	END

	/* カーソルを閉じる */
	Close csrMF

	/* カーソルを削除 */
	DEALLOCATE csrMF
END

/* コミット */
COMMIT TRANSACTION		
RETURN @intError 


ERROR_ROLLBACK:
/* ロールバック */
ROLLBACK TRANSACTION

RETURN @intError


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

