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

