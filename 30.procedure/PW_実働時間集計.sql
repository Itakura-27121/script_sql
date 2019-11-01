if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PW_実働時間集計]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PW_実働時間集計]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE  PROCEDURE PW_実働時間集計
			@varZenkaiTime varchar(19),
			@varKonkaiTime varchar(19),
			@msg varchar(8000) output

AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名　　:	PW_実働時間集計
■	版数　　　:	1.1.1
■	機能概要　:	日別実働時間Fの集計を行う
■	引数			:@varZenkaiTime(IN)	前回集計日時
■						:@varKonkaiTime(IN)	今回集計日時
■	戻り値		:@msg(OUT)					エラーメッセージ
■	備考　　　:
■	更新履歴　: 2001/09/06 	新規作成 by 山村
■	更新履歴　: Rev.1.1.0 2002/01/16 「B_日別実働時間F」→「VA_日別実働時間」に変更 By J.Y 
■	更新履歴  : Rev 1.1.1 2002/04/25  エラー時処理追加 By J.Yamaguchi
■	更新履歴  : Rev 1.2.1 2003/03/03  年度取得部変更 By 山村
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

SET NoCount ON

/*------------------*/
/*		定		義			*/
/*------------------*/
--★企業M★
DECLARE @numKigyoCd_M		numeric(8,0)			--企業CD
DECLARE @varKessanTuki		varchar(2)			--決算月
DECLARE @varKessanBi		varchar(2)			--決算日
DECLARE @numNendoFlg		numeric(1,0)			--年度ﾌﾗｸﾞ
DECLARE @numGetudoFlg		numeric(1,0)			--月度ﾌﾗｸﾞ

--★日別実働時間F★
DECLARE @numKigyoCd_U		numeric(8,0)			--企業CD
DECLARE @numTenpoCd		numeric(4,0)			--店舗CD
DECLARE @numBusyoCd		numeric(4,0)			--部署CD
DECLARE @varNengetudo		varchar(7)			--年月度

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

	--●日別実働時間Fカーソル定義●
	DECLARE csrYosan CURSOR  FOR

		SELECT 
			企業CD, 
			店舗CD,
			部署CD, 
			CASE 
			WHEN @varKessanBi ='00' THEN LEFT(年月日,4)
			WHEN  SUBSTRING(年月日,6,2)='12' and SUBSTRING(年月日,9,2) > @varKessanBi 
				THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,年月日)))
			WHEN  SUBSTRING(年月日,6,2)='01' and SUBSTRING(年月日,9,2) <= @varKessanBi 
				THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,年月日)))
			ELSE LEFT(年月日,4)
			END  +  '/' + 
			CASE 
			WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,年月日)),2) 
			WHEN SUBSTRING(年月日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,年月日))),2) 
			WHEN SUBSTRING(年月日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,年月日)))),2)
			END

		FROM 
			VA_日別実働時間
		WHERE 
			企業CD	=   @numKigyoCd_M
			AND	更新日付 >= @varZenkaiTime
			AND	更新日付 < @varKonkaiTime
		GROUP BY 
			企業CD, 
			店舗CD, 
			部署CD,
			CASE 
			WHEN @varKessanBi ='00' THEN LEFT(年月日,4)
			WHEN  SUBSTRING(年月日,6,2)='12' and SUBSTRING(年月日,9,2) > @varKessanBi 
				THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,年月日)))
			WHEN  SUBSTRING(年月日,6,2)='01' and SUBSTRING(年月日,9,2) <= @varKessanBi 
				THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,年月日)))
			ELSE LEFT(年月日,4)
			END  +  '/' + 
			CASE 
			WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,年月日)),2) 
			WHEN SUBSTRING(年月日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,年月日))),2) 
			WHEN SUBSTRING(年月日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,年月日)))),2)
			END
	

	--●カーソルのオープン●
	OPEN csrYosan

	
	--●レコードデータの読み込み（日別実働時間F）●
	FETCH NEXT FROM csrYosan
	INTO @numKigyoCd_U,@numTenpoCd,@numBusyoCd,@varNengetudo

		--●取得レコード数分繰り返す●
		WHILE @@FETCH_STATUS <> -1
		BEGIN

			--データ削除
			DELETE FROM 
				B_月別実働時間F
			WHERE
				企業CD	=  @numKigyoCd_U
			AND	店舗CD	=  @numTenpoCd
			AND	部署CD	=  @numBusyoCd
			AND	年月	=  @varNengetudo

			select @errcd = @@error
			IF @errcd <> 0 GOTO Error_Proc

			--データ追加
			INSERT INTO B_月別実働時間F ( 
				企業CD, 
				店舗CD, 
				部署CD,
				年月, 
				年度, 
				人数, 
				実労働時間, 
				応援時間IN, 
				応援時間OUT,
				ﾕｰｻﾞID,
				更新日付 )
			SELECT 
				VA_日別実働時間.企業CD, 
				VA_日別実働時間.店舗CD, 
				VA_日別実働時間.部署CD,
				CASE 
				WHEN @varKessanBi ='00' THEN LEFT(年月日,4)
				WHEN  SUBSTRING(年月日,6,2)='12' and SUBSTRING(年月日,9,2) > @varKessanBi 
					THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,年月日)))
				WHEN  SUBSTRING(年月日,6,2)='01' and SUBSTRING(年月日,9,2) <= @varKessanBi 
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,年月日)))
				ELSE LEFT(年月日,4)
				END  +  '/' + 
				CASE 
				WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,年月日)),2) 
				WHEN SUBSTRING(年月日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,年月日))),2) 
				WHEN SUBSTRING(年月日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,年月日)))),2)
				END,
				CASE
				WHEN CONVERT(varchar,SUBSTRING(年月日,6,5)) > @varKessanTuki + '/' + @varKessanBi		
				
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numNendoFlg,年月日)))
					ELSE CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,-1,DATEADD(yyyy,@numNendoFlg,年月日))))	
				
				END,
				Sum(人数) AS 人数, 
				Sum(実労働時間) AS 実労働時間, 
				Sum(応援時間IN) AS 応援時間IN,
				Sum(応援時間OUT) AS 応援時間OUT,
				'GWF060',
				REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

			FROM 
				VA_日別実働時間
			GROUP BY 
				VA_日別実働時間.企業CD, 
				VA_日別実働時間.店舗CD, 
				VA_日別実働時間.部署CD,
				CASE 
				WHEN @varKessanBi ='00' THEN LEFT(年月日,4)
				WHEN  SUBSTRING(年月日,6,2)='12' and SUBSTRING(年月日,9,2) > @varKessanBi 
					THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,年月日)))
				WHEN  SUBSTRING(年月日,6,2)='01' and SUBSTRING(年月日,9,2) <= @varKessanBi 
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,年月日)))
				ELSE LEFT(年月日,4)
				END  +  '/' + 
				CASE 
				WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,年月日)),2) 
				WHEN SUBSTRING(年月日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,年月日))),2) 
				WHEN SUBSTRING(年月日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,年月日)))),2)
				END,
				CASE
				WHEN CONVERT(varchar,SUBSTRING(年月日,6,5)) > @varKessanTuki + '/' + @varKessanBi		
				
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numNendoFlg,年月日)))
					ELSE CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,-1,DATEADD(yyyy,@numNendoFlg,年月日))))	
				
				END
			HAVING 
				VA_日別実働時間.企業CD=@numKigyoCd_U 
			AND 	VA_日別実働時間.店舗CD=@numTenpoCd
			AND 	VA_日別実働時間.部署CD=@numBusyoCd
			AND	(CASE 
				WHEN @varKessanBi ='00' THEN LEFT(年月日,4)
				WHEN  SUBSTRING(年月日,6,2)='12' and SUBSTRING(年月日,9,2) > @varKessanBi 
					THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,年月日)))
				WHEN  SUBSTRING(年月日,6,2)='01' and SUBSTRING(年月日,9,2) <= @varKessanBi 
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,年月日)))
				ELSE LEFT(年月日,4)
				END  +  '/' + 
				CASE 
				WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,年月日)),2) 
				WHEN SUBSTRING(年月日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,年月日))),2) 
				WHEN SUBSTRING(年月日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,年月日)))),2)
				END) =@varNengetudo

			select @errcd = @@error
			IF @errcd <> 0 GOTO Error_Proc

			--●次レコードの読み込み●
			FETCH NEXT FROM csrYosan 
			INTO @numKigyoCd_U,@numTenpoCd,@numBusyoCd,@varNengetudo
			
		END

	/* ●カーソルを閉じる● */
	CLOSE csrYosan
	
	/* ●カーソルを削除● */
	DEALLOCATE csrYosan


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

	set @msg = '「PW_実働時間集計」にてエラー発生'
	set @msg = @msg + 'ＳＱＬエラーコード=[' + cast(@errcd as varchar) + ']'
	set @msg = @msg + '企業CD=[' + cast(@numKigyoCd_U as varchar) + ']'
	set @msg = @msg + '店舗CD=[' + cast(@numTenpoCd as varchar) + ']'
	set @msg = @msg + '部署CD=[' + cast(@numBusyoCd as varchar) + ']'
	set @msg = @msg + '年月=[' + cast(@varNengetudo as varchar) + ']'

	ROLLBACK TRANSACTION	/* ロールバック */
	RETURN 1


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

