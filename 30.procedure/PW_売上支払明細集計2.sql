if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PW_売上支払明細集計2]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PW_売上支払明細集計2]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

CREATE  PROCEDURE PW_売上支払明細集計2
			@varZenkaiTime varchar(19),
			@varKonkaiTime varchar(19),
			@msg varchar(8000) output
AS

/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	PW_売上支払明細集計2
■	版数		:	13.3.1
■	機能概要	:	日別売上支払明細F2の集計を行う
■	引数		:
■	戻り値		:
■	備考		:
■	更新履歴	: 	2013/3/1 	新規作成 by 土井
■	            : 	2021.6.16   No.208 NEC集信売上区分取込処理拡張の件（s-1087） by 倉元
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

SET NoCount ON

/*------------------*/
/*		定		義			*/
/*------------------*/
--★企業M★
DECLARE @numKigyoCd_M		numeric(8,0)			--企業CD
DECLARE @varKessanTuki		varchar(2)			--決算月
DECLARE @varKessanBi		varchar(2)				--決算日
DECLARE @numNendoFlg		numeric(1,0)			--年度ﾌﾗｸﾞ
DECLARE @numGetudoFlg		numeric(1,0)			--月度ﾌﾗｸﾞ

--★日別売上支払明細F★
DECLARE @numKigyoCd_U		numeric(8,0)			--企業CD
DECLARE @numTenpoCd		numeric(4,0)				--店舗CD
DECLARE @varNengetudo		varchar(7)				--年月度

DECLARE @errcd					int								--エラーコード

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

	--●日別売上支払明細Fカーソル定義●
	DECLARE csrUriDay CURSOR  FOR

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
			A_日別売上支払明細F2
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

	
	--●カーソルのオープン●
	OPEN csrUriDay
	
	--●レコードデータの読み込み（日別売上支払明細F2）●
	FETCH NEXT FROM csrUriDay
	INTO @numKigyoCd_U,@numTenpoCd,@varNengetudo

		--●取得レコード数分繰り返す●
		WHILE @@FETCH_STATUS <> -1
		BEGIN

			--データ削除
			DELETE FROM 
				A_月別売上支払明細F2
			WHERE
					企業CD		=  @numKigyoCd_U
			AND	店舗CD		=  @numTenpoCd
			AND	売上年月	=  @varNengetudo

			select @errcd = @@error
			IF @errcd <> 0 GOTO Error_Proc

			--データ追加
			INSERT INTO A_月別売上支払明細F2 ( 
				企業CD, 
				店舗CD, 
				売上年月, 
				計22回数, 
				計22金額, 
				計23回数, 
				計23金額, 
				計24回数, 
				計24金額, 
				計25回数, 
				計25金額, 
				計26回数, 
				計26金額, 
				計27回数, 
				計27金額, 
				計28回数, 
				計28金額, 
				計29回数, 
				計29金額, 
				計30回数, 
				計30金額, 
				計31回数, 
				計31金額, 
				計32回数, 
				計32金額, 
				計33回数, 
				計33金額, 
				計34回数, 
				計34金額, 
				計35回数, 
				計35金額, 
				計36回数, 
				計36金額, 
				計37回数, 
				計37金額, 
				計38回数, 
				計38金額, 
				計39回数, 
				計39金額, 
				計40回数, 
				計40金額, 
				計41回数, 
				計41金額, 
				計42回数, 
				計42金額, 
				計43回数, 
				計43金額, 
				計44回数, 
				計44金額, 
				計45回数, 
				計45金額, 
				計46回数, 
				計46金額, 
				計47回数, 
				計47金額, 
				計48回数, 
				計48金額, 
				計49回数, 
				計49金額, 
				計50回数, 
				計50金額, 
				計51回数, 
				計51金額, 
				計52回数, 
				計52金額, 
				計53回数, 
				計53金額, 
				計54回数, 
				計54金額, 
				計55回数, 
				計55金額, 
				計56回数, 
				計56金額, 
				計57回数, 
				計57金額, 
				計58回数, 
				計58金額, 
				計59回数, 
				計59金額, 
				計60回数, 
				計60金額, 
				計61回数, 
				計61金額, 
				計62回数, 
				計62金額, 
				計63回数, 
				計63金額, 
				計64回数, 
				計64金額, 
				計65回数, 
				計65金額, 
				計66回数, 
				計66金額, 
				計67回数, 
				計67金額, 
				計68回数, 
				計68金額, 
				計69回数, 
				計69金額, 
				計70回数, 
				計70金額, 
				計71回数, 
				計71金額, 
				計72回数, 
				計72金額, 
				計73回数, 
				計73金額, 
				計74回数, 
				計74金額, 
				計75回数, 
				計75金額, 
				計76回数, 
				計76金額, 
				計77回数, 
				計77金額, 
				計78回数, 
				計78金額, 
				計79回数, 
				計79金額, 
				計80回数, 
				計80金額, 
				計81回数, 
				計81金額, 
				計82回数, 
				計82金額, 
				計83回数, 
				計83金額, 
				計84回数, 
				計84金額, 
				計85回数, 
				計85金額, 
				計86回数, 
				計86金額, 
				計87回数, 
				計87金額, 
				計88回数, 
				計88金額, 
				計89回数, 
				計89金額, 
				計90回数, 
				計90金額, 
				計91回数, 
				計91金額, 
				計92回数, 
				計92金額, 
				計93回数, 
				計93金額, 
				計94回数, 
				計94金額, 
				計95回数, 
				計95金額, 
				計96回数, 
				計96金額, 
				計97回数, 
				計97金額, 
				計98回数, 
				計98金額, 
				計99回数, 
				計99金額, 
				ﾕｰｻﾞID,
				更新日付 )
			SELECT 
				A_日別売上支払明細F2.企業CD, 
				A_日別売上支払明細F2.店舗CD, 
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
				Sum(計22回数) AS 計22回数, 
				Sum(計22金額) AS 計22金額, 
				Sum(計23回数) AS 計23回数, 
				Sum(計23金額) AS 計23金額, 
				Sum(計24回数) AS 計24回数, 
				Sum(計24金額) AS 計24金額, 
				Sum(計25回数) AS 計25回数, 
				Sum(計25金額) AS 計25金額, 
				Sum(計26回数) AS 計26回数, 
				Sum(計26金額) AS 計26金額, 
				Sum(計27回数) AS 計27回数, 
				Sum(計27金額) AS 計27金額, 
				Sum(計28回数) AS 計28回数, 
				Sum(計28金額) AS 計28金額, 
				Sum(計29回数) AS 計29回数, 
				Sum(計29金額) AS 計29金額, 
				Sum(計30回数) AS 計30回数, 
				Sum(計30金額) AS 計30金額, 
				Sum(計31回数) AS 計31回数, 
				Sum(計31金額) AS 計31金額, 
				Sum(計32回数) AS 計32回数, 
				Sum(計32金額) AS 計32金額, 
				Sum(計33回数) AS 計33回数, 
				Sum(計33金額) AS 計33金額, 
				Sum(計34回数) AS 計34回数, 
				Sum(計34金額) AS 計34金額, 
				Sum(計35回数) AS 計35回数, 
				Sum(計35金額) AS 計35金額, 
				Sum(計36回数) AS 計36回数, 
				Sum(計36金額) AS 計36金額, 
				Sum(計37回数) AS 計37回数, 
				Sum(計37金額) AS 計37金額, 
				Sum(計38回数) AS 計38回数, 
				Sum(計38金額) AS 計38金額, 
				Sum(計39回数) AS 計39回数, 
				Sum(計39金額) AS 計39金額, 
				Sum(計40回数) AS 計40回数, 
				Sum(計40金額) AS 計40金額, 
				Sum(計41回数) AS 計41回数, 
				Sum(計41金額) AS 計41金額, 
				Sum(計42回数) AS 計42回数, 
				Sum(計42金額) AS 計42金額, 
				Sum(計43回数) AS 計43回数, 
				Sum(計43金額) AS 計43金額, 
				Sum(計44回数) AS 計44回数, 
				Sum(計44金額) AS 計44金額, 
				Sum(計45回数) AS 計45回数, 
				Sum(計45金額) AS 計45金額, 
				Sum(計46回数) AS 計46回数, 
				Sum(計46金額) AS 計46金額, 
				Sum(計47回数) AS 計47回数, 
				Sum(計47金額) AS 計47金額, 
				Sum(計48回数) AS 計48回数, 
				Sum(計48金額) AS 計48金額, 
				Sum(計49回数) AS 計49回数, 
				Sum(計49金額) AS 計49金額, 
				Sum(計50回数) AS 計50回数, 
				Sum(計50金額) AS 計50金額, 
				Sum(計51回数) AS 計51回数, 
				Sum(計51金額) AS 計51金額, 
				Sum(計52回数) AS 計52回数, 
				Sum(計52金額) AS 計52金額, 
				Sum(計53回数) AS 計53回数, 
				Sum(計53金額) AS 計53金額, 
				Sum(計54回数) AS 計54回数, 
				Sum(計54金額) AS 計54金額, 
				Sum(計55回数) AS 計55回数, 
				Sum(計55金額) AS 計55金額, 
				Sum(計56回数) AS 計56回数, 
				Sum(計56金額) AS 計56金額, 
				Sum(計57回数) AS 計57回数, 
				Sum(計57金額) AS 計57金額, 
				Sum(計58回数) AS 計58回数, 
				Sum(計58金額) AS 計58金額, 
				Sum(計59回数) AS 計59回数, 
				Sum(計59金額) AS 計59金額, 
				Sum(計60回数) AS 計60回数, 
				Sum(計60金額) AS 計60金額, 
				Sum(計61回数) AS 計61回数, 
				Sum(計61金額) AS 計61金額, 
				Sum(計62回数) AS 計62回数, 
				Sum(計62金額) AS 計62金額, 
				Sum(計63回数) AS 計63回数, 
				Sum(計63金額) AS 計63金額, 
				Sum(計64回数) AS 計64回数, 
				Sum(計64金額) AS 計64金額, 
				Sum(計65回数) AS 計65回数, 
				Sum(計65金額) AS 計65金額, 
				Sum(計66回数) AS 計66回数, 
				Sum(計66金額) AS 計66金額, 
				Sum(計67回数) AS 計67回数, 
				Sum(計67金額) AS 計67金額, 
				Sum(計68回数) AS 計68回数, 
				Sum(計68金額) AS 計68金額, 
				Sum(計69回数) AS 計69回数, 
				Sum(計69金額) AS 計69金額, 
				Sum(計70回数) AS 計70回数, 
				Sum(計70金額) AS 計70金額, 
				Sum(計71回数) AS 計71回数, 
				Sum(計71金額) AS 計71金額, 
				Sum(計72回数) AS 計72回数, 
				Sum(計72金額) AS 計72金額, 
				Sum(計73回数) AS 計73回数, 
				Sum(計73金額) AS 計73金額, 
				Sum(計74回数) AS 計74回数, 
				Sum(計74金額) AS 計74金額, 
				Sum(計75回数) AS 計75回数, 
				Sum(計75金額) AS 計75金額, 
				Sum(計76回数) AS 計76回数, 
				Sum(計76金額) AS 計76金額, 
				Sum(計77回数) AS 計77回数, 
				Sum(計77金額) AS 計77金額, 
				Sum(計78回数) AS 計78回数, 
				Sum(計78金額) AS 計78金額, 
				Sum(計79回数) AS 計79回数, 
				Sum(計79金額) AS 計79金額, 
				Sum(計80回数) AS 計80回数, 
				Sum(計80金額) AS 計80金額, 
				Sum(計81回数) AS 計81回数, 
				Sum(計81金額) AS 計81金額, 
				Sum(計82回数) AS 計82回数, 
				Sum(計82金額) AS 計82金額, 
				Sum(計83回数) AS 計83回数, 
				Sum(計83金額) AS 計83金額, 
				Sum(計84回数) AS 計84回数, 
				Sum(計84金額) AS 計84金額, 
				Sum(計85回数) AS 計85回数, 
				Sum(計85金額) AS 計85金額, 
				Sum(計86回数) AS 計86回数, 
				Sum(計86金額) AS 計86金額, 
				Sum(計87回数) AS 計87回数, 
				Sum(計87金額) AS 計87金額, 
				Sum(計88回数) AS 計88回数, 
				Sum(計88金額) AS 計88金額, 
				Sum(計89回数) AS 計89回数, 
				Sum(計89金額) AS 計89金額, 
				Sum(計90回数) AS 計90回数, 
				Sum(計90金額) AS 計90金額, 
				Sum(計91回数) AS 計91回数, 
				Sum(計91金額) AS 計91金額, 
				Sum(計92回数) AS 計92回数, 
				Sum(計92金額) AS 計92金額, 
				Sum(計93回数) AS 計93回数, 
				Sum(計93金額) AS 計93金額, 
				Sum(計94回数) AS 計94回数, 
				Sum(計94金額) AS 計94金額, 
				Sum(計95回数) AS 計95回数, 
				Sum(計95金額) AS 計95金額, 
				Sum(計96回数) AS 計96回数, 
				Sum(計96金額) AS 計96金額, 
				Sum(計97回数) AS 計97回数, 
				Sum(計97金額) AS 計97金額, 
				Sum(計98回数) AS 計98回数, 
				Sum(計98金額) AS 計98金額, 
				Sum(計99回数) AS 計99回数, 
				Sum(計99金額) AS 計99金額, 
				'GWF060',
				REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

			FROM 
				A_日別売上支払明細F2
			GROUP BY 
				A_日別売上支払明細F2.企業CD, 
				A_日別売上支払明細F2.店舗CD, 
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
			HAVING 
				A_日別売上支払明細F2.企業CD=@numKigyoCd_U 
			AND 	A_日別売上支払明細F2.店舗CD=@numTenpoCd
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

	set @msg = '「PW_売上支払明細集計2」にてエラー発生'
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

