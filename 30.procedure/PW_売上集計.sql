if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PW_売上集計]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PW_売上集計]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE  PROCEDURE PW_売上集計
			@varZenkaiTime varchar(19),
			@varKonkaiTime varchar(19),
			@msg varchar(8000) output
AS

/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		: PW_売上集計
■	版数		: 19.9.12
■	機能概要	: 日別売上Fの集計を行う
■	引数		: @varZenkaiTime(IN)：前回集計日時
■				: @varKonkaiTime(IN)：今回集計日時
■	戻り値		: @msg(OUT)			：エラーメッセージ
■	備考		:
■	更新履歴	: 2001/08/16 	新規作成 by 大谷
■	更新履歴	: 2002/04/25  Rev 1.0.1	エラー時処理追加 By J.Yamaguchi
■	更新履歴	: 2003/03/03  Rev 1.1.1	年度取得部変更 By 山村
■	更新履歴	: 2003/06/09  Rev 3.6.9 集計対象取得方法変更 by 山村
■	更新履歴	: 2006/03/15  Rev 6.3.15 1950年以前を対象から除外 by toho大森
■	更新履歴	: 2015/06/18  Rev 15.6.18 値割引税 項目追加漏れ対応 by tamura
■	更新履歴	: 2019/09/12  Rev 19.9.12 No.18_015 軽減税率対応(s-57) - ⑥売上管理 by 川村
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

SET NoCount ON

/*------------------*/
/*		定		義			*/
/*------------------*/
--★企業M★
DECLARE @numKigyoCd_M		numeric(8,0)			--企業CD
DECLARE @varKessanTuki		varchar(2)			    --決算月
DECLARE @varKessanBi		varchar(2)				--決算日
DECLARE @numNendoFlg		numeric(1,0)			--年度ﾌﾗｸﾞ
DECLARE @numGetudoFlg		numeric(1,0)			--月度ﾌﾗｸﾞ

--★日別売上F★
DECLARE @numKigyoCd_U		numeric(8,0)			--企業CD
DECLARE @numTenpoCd		numeric(4,0)				--店舗CD
DECLARE @varNengetudo		varchar(7)				--年月度

DECLARE @errcd					int					--エラーコード

/*------------------*/
/*	処理       	*/
/*------------------*/

BEGIN TRANSACTION	/* トランザクション */

--◆企業Mカーソル定義◆
DECLARE csrKigyo CURSOR  FOR

	SELECT 
		企業CD,
		CASE 決算月+1
		WHEN 13 THEN CONVERT(varchar,'01')
		ELSE RIGHT('00' + CONVERT(varchar,決算月+1),2)
		END,
		CASE 決算日
		WHEN 99 THEN CONVERT(varchar,'00')
		ELSE RIGHT('00' + CONVERT(varchar,決算日),2)
		END,
		年度ﾌﾗｸﾞ,
		月度ﾌﾗｸﾞ
	FROM 
		M_企業


--◆カーソルのオープン◆
OPEN csrKigyo

--◆レコードデータの読み込み（企業M）◆
FETCH NEXT FROM csrKigyo
INTO @numKigyoCd_M,@varKessanTuki,@varKessanBi,@numNendoFlg,@numGetudoFlg

--◆取得レコード数分繰り返す（企業CD分）◆
WHILE @@FETCH_STATUS <> -1
BEGIN

	--●日別売上Fカーソル定義●
	DECLARE csrUriDay CURSOR  FOR

-- 集計対象取得方法変更 --s
/*

		SELECT 
			企業CD, 
			店舗CD, 
			CASE 
			WHEN @varKessanBi ='00' THEN LEFT(売上日,4)
			WHEN  SUBSTRING(売上日,6,2)='12' and SUBSTRING(売上日,9,2) > @varKessanBi 
				THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,売上日)))
			WHEN  SUBSTRING(売上日,6,2)='01' and SUBSTRING(売上日,9,2) <= @varKessanBi 
				THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,売上日)))
			ELSE LEFT(売上日,4)
			END  +  '/' + 
			CASE 
			WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,売上日)),2) 
			WHEN SUBSTRING(売上日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,売上日))),2) 
			WHEN SUBSTRING(売上日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,売上日)))),2)
			END

		FROM 
			A_日別売上F
		WHERE 
			企業CD	=   @numKigyoCd_M
			AND	更新日付 >= @varZenkaiTime
			AND	更新日付 < @varKonkaiTime
		GROUP BY 
			企業CD, 
			店舗CD, 
			CASE 
			WHEN @varKessanBi ='00' THEN LEFT(売上日,4)
			WHEN  SUBSTRING(売上日,6,2)='12' and SUBSTRING(売上日,9,2) > @varKessanBi 
				THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,売上日)))
			WHEN  SUBSTRING(売上日,6,2)='01' and SUBSTRING(売上日,9,2) <= @varKessanBi 
				THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,売上日)))
			ELSE LEFT(売上日,4)
			END  +  '/' + 
			CASE 
			WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,売上日)),2) 
			WHEN SUBSTRING(売上日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,売上日))),2) 
			WHEN SUBSTRING(売上日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,売上日)))),2)
			END
*/

		SELECT 
			企業CD, 
			店舗CD, 
			CASE 
			WHEN @varKessanBi ='00' THEN LEFT(売上日,4)
			WHEN  SUBSTRING(売上日,6,2)='12' and SUBSTRING(売上日,9,2) > @varKessanBi 
				THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,売上日)))
			WHEN  SUBSTRING(売上日,6,2)='01' and SUBSTRING(売上日,9,2) <= @varKessanBi 
				THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,売上日)))
			ELSE LEFT(売上日,4)
			END  +  '/' + 
			CASE 
			WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,売上日)),2) 
			WHEN SUBSTRING(売上日,9,2) > @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,売上日))),2) 
			WHEN SUBSTRING(売上日,9,2) <= @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,売上日)))),2)
			END
		FROM 
			A_日別売上F
		WHERE 
			企業CD	=   @numKigyoCd_M
			AND	更新日付 >= @varZenkaiTime
			AND	更新日付 < @varKonkaiTime

		UNION
			
		SELECT 
			企業CD,
			店舗CD,
			CASE 
			WHEN @varKessanBi ='00' THEN LEFT(旧売上日,4)
			WHEN  SUBSTRING(旧売上日,6,2)='12' and SUBSTRING(旧売上日,9,2) > @varKessanBi 
				THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,旧売上日)))
			WHEN  SUBSTRING(旧売上日,6,2)='01' and SUBSTRING(旧売上日,9,2) <= @varKessanBi 
				THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,旧売上日)))
			ELSE LEFT(旧売上日,4)
			END  +  '/' + 
			CASE 
			WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,旧売上日)),2) 
			WHEN SUBSTRING(旧売上日,9,2) > @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,旧売上日))),2) 
			WHEN SUBSTRING(旧売上日,9,2) <= @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,旧売上日)))),2)
			END
		FROM 
			AK_履歴F
		WHERE 
			企業CD	=   @numKigyoCd_M
			AND	更新日付 >= @varZenkaiTime
			AND	更新日付 < @varKonkaiTime
			AND	旧売上日 >= '1950/01/01'
		UNION
			
		SELECT 
			企業CD,
			店舗CD,
			CASE 
			WHEN @varKessanBi ='00' THEN LEFT(新売上日,4)
			WHEN  SUBSTRING(新売上日,6,2)='12' and SUBSTRING(新売上日,9,2) > @varKessanBi 
				THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,新売上日)))
			WHEN  SUBSTRING(新売上日,6,2)='01' and SUBSTRING(新売上日,9,2) <= @varKessanBi 
				THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,新売上日)))
			ELSE LEFT(新売上日,4)
			END  +  '/' + 
			CASE 
			WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,新売上日)),2) 
			WHEN SUBSTRING(新売上日,9,2) > @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,新売上日))),2) 
			WHEN SUBSTRING(新売上日,9,2) <= @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,新売上日)))),2)
			END
		FROM 
			AK_履歴F
		WHERE 
			企業CD	=   @numKigyoCd_M
			AND	更新日付 >= @varZenkaiTime
			AND	更新日付 < @varKonkaiTime
			AND	新売上日 <> '9999/99/99'

		GROUP BY 
			企業CD, 
			店舗CD, 
			CASE 
			WHEN @varKessanBi ='00' THEN LEFT(新売上日,4)
			WHEN  SUBSTRING(新売上日,6,2)='12' and SUBSTRING(新売上日,9,2) > @varKessanBi 
				THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,新売上日)))
			WHEN  SUBSTRING(新売上日,6,2)='01' and SUBSTRING(新売上日,9,2) <= @varKessanBi 
				THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,新売上日)))
			ELSE LEFT(新売上日,4)
			END  +  '/' + 
			CASE 
			WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,新売上日)),2) 
			WHEN SUBSTRING(新売上日,9,2) > @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,新売上日))),2) 
			WHEN SUBSTRING(新売上日,9,2) <= @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,新売上日)))),2)
			END

-- 集計対象取得方法変更 --e
	
	--●カーソルのオープン●
	OPEN csrUriDay
	
	--●レコードデータの読み込み（日別売上F）●
	FETCH NEXT FROM csrUriDay
	INTO @numKigyoCd_U,@numTenpoCd,@varNengetudo

		--●取得レコード数分繰り返す●
		WHILE @@FETCH_STATUS <> -1
		BEGIN

			--データ削除
			DELETE FROM 
				A_月別売上F
			WHERE
					企業CD		=  @numKigyoCd_U
			AND	店舗CD		=  @numTenpoCd
			AND	売上年月	=  @varNengetudo

			select @errcd = @@error
			IF @errcd <> 0 GOTO Error_Proc

			--データ追加
			INSERT INTO A_月別売上F ( 
				企業CD, 
				店舗CD, 
				売上年月, 
				売上年度, 
				総売上, 
				割引件数, 
				割引金額, 
				値引件数, 
				値引金額, 
				販促券件数, 
				販促券金額, 
				ｻｰﾋﾞｽ料, 
				純売上, 
				外税対象売上, 
				内税対象売上, 
				非課税対象売上, 
				消費税, 
				内税消費税, 
				組数, 
				客数, 
				現金売上件数, 
				現金売上金額, 
				ｸﾚｼﾞｯﾄ売上件数, 
				ｸﾚｼﾞｯﾄ売上金額, 
				金券売上件数, 
				金券売上金額, 
				ｸｰﾎﾟﾝ売上釣銭あり件数, 
				ｸｰﾎﾟﾝ売上釣銭あり金額, 
				ｸｰﾎﾟﾝ売上釣銭なし件数, 
				ｸｰﾎﾟﾝ売上釣銭なし金額, 
				掛売売上件数, 
				掛売売上金額, 
				端数値引件数, 
				端数値引金額, 
				戻し件数, 
				戻し金額, 
				訂正件数, 
				訂正金額, 
				準備金, 
				入金件数, 
				入金金額, 
				出金件数, 
				出金金額, 
				返金件数, 
				返金金額, 
				ﾚｼﾞ残高, 
				銀行入金額, 
				釣銭回収額, 
				過不足,
				売上件数,
				値割引税,
				ﾕｰｻﾞID,
				更新日付,
				外税対象売上_標準税率分,
				外税対象売上_軽減税率分,
				内税対象売上_標準税率分,
				内税対象売上_軽減税率分,
				消費税_標準税率分,
				消費税_軽減税率分,
				内税消費税_標準税率分,
				内税消費税_軽減税率分 )
			SELECT 
				A_日別売上F.企業CD, 
				A_日別売上F.店舗CD, 
				CASE 
				WHEN @varKessanBi ='00' THEN LEFT(売上日,4)
				WHEN  SUBSTRING(売上日,6,2)='12' and SUBSTRING(売上日,9,2) > @varKessanBi 
					THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,売上日)))
				WHEN  SUBSTRING(売上日,6,2)='01' and SUBSTRING(売上日,9,2) <= @varKessanBi 
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,売上日)))
				ELSE LEFT(売上日,4)
				END  +  '/' + 
				CASE 
				WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,売上日)),2) 
				WHEN SUBSTRING(売上日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,売上日))),2) 
				WHEN SUBSTRING(売上日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,売上日)))),2)
				END,
				CASE
				WHEN CONVERT(varchar,SUBSTRING(売上日,6,5)) > @varKessanTuki + '/' + @varKessanBi		
				
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numNendoFlg,売上日)))
					ELSE CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,-1,DATEADD(yyyy,@numNendoFlg,売上日))))	
				
				END,
				Sum(総売上) AS 総売上, 
				Sum(割引件数) AS 割引件数, 
				Sum(割引金額) AS 割引金額, 
				Sum(値引件数) AS 値引件数, 
				Sum(値引金額) AS 値引金額, 
				Sum(販促券件数) AS 販促券件数, 
				Sum(販促券金額) AS 販促券金額, 
				Sum(ｻｰﾋﾞｽ料) AS ｻｰﾋﾞｽ料, 
				Sum(純売上) AS 純売上, 
				Sum(外税対象売上) AS 外税対象売上, 
				Sum(内税対象売上) AS 内税対象売上, 
				Sum(非課税対象売上) AS 非課税対象売上, 
				Sum(消費税) AS 消費税, 
				Sum(内税消費税) AS 内税消費税, 
				Sum(組数) AS 組数, 
				Sum(客数) AS 客数, 
				Sum(現金売上件数) AS 現金売上件数, 
				Sum(現金売上金額) AS 現金売上金額, 
				Sum(ｸﾚｼﾞｯﾄ売上件数) AS ｸﾚｼﾞｯﾄ売上件数, 
				Sum(ｸﾚｼﾞｯﾄ売上金額) AS ｸﾚｼﾞｯﾄ売上金額, 
				Sum(金券売上件数) AS 金券売上件数, 
				Sum(金券売上金額) AS 金券売上金額, 
				Sum(ｸｰﾎﾟﾝ売上釣銭あり件数) AS ｸｰﾎﾟﾝ売上釣銭あり件数, 
				Sum(ｸｰﾎﾟﾝ売上釣銭あり金額) AS ｸｰﾎﾟﾝ売上釣銭あり金額, 
				Sum(ｸｰﾎﾟﾝ売上釣銭なし件数) AS ｸｰﾎﾟﾝ売上釣銭なし件数, 
				Sum(ｸｰﾎﾟﾝ売上釣銭なし金額) AS ｸｰﾎﾟﾝ売上釣銭なし金額, 
				Sum(掛売売上件数) AS 掛売売上件数, 
				Sum(掛売売上金額) AS 掛売売上金額, 
				Sum(端数値引件数) AS 端数値引件数, 
				Sum(端数値引金額) AS 端数値引金額, 
				Sum(戻し件数) AS 戻し件数, 
				Sum(戻し金額) AS 戻し金額, 
				Sum(訂正件数) AS 訂正件数, 
				Sum(訂正金額) AS 訂正金額, 
				Sum(準備金) AS 準備金, 
				Sum(入金件数) AS 入金件数, 
				Sum(入金金額) AS 入金金額, 
				Sum(出金件数) AS 出金件数, 
				Sum(出金金額) AS 出金金額, 
				Sum(返金件数) AS 返金件数, 
				Sum(返金金額) AS 返金金額, 
				Sum(ﾚｼﾞ残高) AS ﾚｼﾞ残高, 
				Sum(銀行入金額) AS 銀行入金額, 
				Sum(釣銭回収額) AS 釣銭回収額, 
				Sum(過不足) AS 過不足,
				Count(企業CD) AS 売上件数,
				Sum(値割引税) AS 値割引税,
				'GWF060' AS ﾕｰｻﾞID,
				REPLACE(CONVERT(varchar,GETDATE(),120),'-','/') AS 更新日付,
				Sum(ISNULL(外税対象売上_標準税率分,0)) AS 外税対象売上_標準税率分,
				Sum(ISNULL(外税対象売上_軽減税率分,0)) AS 外税対象売上_軽減税率分,
				Sum(ISNULL(内税対象売上_標準税率分,0)) AS 内税対象売上_標準税率分,
				Sum(ISNULL(内税対象売上_軽減税率分,0)) AS 内税対象売上_軽減税率分,
				Sum(ISNULL(消費税_標準税率分,0)) AS 消費税_標準税率分,
				Sum(ISNULL(消費税_軽減税率分,0)) AS 消費税_軽減税率分,
				Sum(ISNULL(内税消費税_標準税率分,0)) AS 内税消費税_標準税率分,
				Sum(ISNULL(内税消費税_軽減税率分,0)) AS 内税消費税_軽減税率分
				
			FROM 
				A_日別売上F
			GROUP BY 
				A_日別売上F.企業CD, 
				A_日別売上F.店舗CD, 
				CASE 
				WHEN @varKessanBi ='00' THEN LEFT(売上日,4)
				WHEN  SUBSTRING(売上日,6,2)='12' and SUBSTRING(売上日,9,2) > @varKessanBi 
					THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,売上日)))
				WHEN  SUBSTRING(売上日,6,2)='01' and SUBSTRING(売上日,9,2) <= @varKessanBi 
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,売上日)))
				ELSE LEFT(売上日,4)
				END  +  '/' + 
				CASE 
				WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,売上日)),2) 
				WHEN SUBSTRING(売上日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,売上日))),2) 
				WHEN SUBSTRING(売上日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,売上日)))),2)
				END,
				CASE
				WHEN CONVERT(varchar,SUBSTRING(売上日,6,5)) > @varKessanTuki + '/' + @varKessanBi		
				
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numNendoFlg,売上日)))
					ELSE CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,-1,DATEADD(yyyy,@numNendoFlg,売上日))))	
				
				END
			HAVING 
				A_日別売上F.企業CD=@numKigyoCd_U 
			AND 	A_日別売上F.店舗CD=@numTenpoCd
			AND	(CASE 
				WHEN @varKessanBi ='00' THEN LEFT(売上日,4)
				WHEN  SUBSTRING(売上日,6,2)='12' and SUBSTRING(売上日,9,2) > @varKessanBi 
					THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,売上日)))
				WHEN  SUBSTRING(売上日,6,2)='01' and SUBSTRING(売上日,9,2) <= @varKessanBi 
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,売上日)))
				ELSE LEFT(売上日,4)
				END  +  '/' + 
				CASE 
				WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,売上日)),2) 
				WHEN SUBSTRING(売上日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,売上日))),2) 
				WHEN SUBSTRING(売上日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,売上日)))),2)
				END) =@varNengetudo

			select @errcd = @@error
			IF @errcd <> 0 GOTO Error_Proc

			--●次レコードの読み込み●
			FETCH NEXT FROM csrUriDay 
			INTO @numKigyoCd_U,@numTenpoCd,@varNengetudo
			
		END

	/* ●カーソルを閉じる● */
	CLOSE csrUriDay
	
	/* ●カーソルを削除● */
	DEALLOCATE csrUriDay

	--◆企業CD・次レコードの読み込み◆
	FETCH NEXT FROM csrKigyo 
	INTO @numKigyoCd_M,@varKessanTuki,@varKessanBi,@numNendoFlg,@numGetudoFlg

END

/* ◆カーソルを閉じる◆ */
CLOSE csrKigyo

/* ◆カーソルを削除◆ */
DEALLOCATE csrKigyo

COMMIT TRANSACTION		/* コミット */
RETURN 0

/* エラー時処理 */

Error_Proc:

	set @msg = '「PW_売上集計」にてエラー発生'
	set @msg = @msg + 'ＳＱＬエラーコード=[' + cast(@errcd as varchar) + ']'
	set @msg = @msg + '企業CD=[' + cast(@numKigyoCd_U as varchar) + ']'
	set @msg = @msg + '店舗CD=[' + cast(@numTenpoCd as varchar) + ']'
	set @msg = @msg + '年月度=[' + cast(@varNengetudo as varchar) + ']'

	ROLLBACK TRANSACTION	/* ロールバック */
	RETURN 1

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

