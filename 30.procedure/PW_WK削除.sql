SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  PROCEDURE PW_WK削除
GO

CREATE  PROCEDURE PW_WK削除
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	PW_WK削除
■	版数			:	1.0.1
■	機能概要	:	各ワークファイルを削除
■	引数			:	@wkDate		作業日付(YYYYMMDD) 省略時はシステム日付を使用
■						:	@SysDate	作業時刻(HH24MISS) 省略時はシステム時刻を使用
■	戻り値		:
■	備考			:
■	更新履歴	: 2001/04/10 	新規作成 by 山口
■	更新履歴	: 2001/05/22 	ﾃｰﾌﾞﾙ変更 by 山村
■	更新履歴	: 2002/01/07 	トランザクション削除 by 山村
■	更新履歴	: 2011/01/06 	履歴ﾃｰﾌﾞﾙへの移行処理追加 by 土井
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

--SET NoCount ON

/*------------------*/
/*		定		義			*/
/*------------------*/
--ファイルからの取得
DECLARE @varFileName	varchar(50)		--ファイル名
DECLARE @numKeepTime	numeric(4,0)		--保存期間(分)
DECLARE @numDelFlg	numeric(1,0)		--削除区分(1:削除　2:履歴→削除)

DECLARE @agstrQuery		varchar(1000)	--SQL文字列
DECLARE @varDelTime		varchar(19)	--削除対象時刻


/*------------------*/
/*       処理      	     */
/*------------------*/

/*BEGIN TRANSACTIONN*/	/* トランザクション */

		--M_ﾃｰﾌﾞﾙ管理 のデータを取得
		DECLARE csrHozon CURSOR  FOR
		--2011/01/06 edit
		--SELECT ﾃｰﾌﾞﾙ名,保存期間 FROM M_ﾃｰﾌﾞﾙ管理 WHERE 削除区分=1
		SELECT ﾃｰﾌﾞﾙ名,保存期間,削除区分 FROM M_ﾃｰﾌﾞﾙ管理 WHERE 削除区分 IN (1, 2)
		
		--カーソルのオープン */
		OPEN csrHozon
		
		--レコードデータの読み込み
		FETCH NEXT FROM csrHozon 
		--2011/01/06 edit
		--INTO @varFileName,@numKeepTime
		INTO @varFileName,@numKeepTime,@numDelFlg

		-- 取得レコード数分繰り返す
		WHILE @@FETCH_STATUS <> -1
		BEGIN
	
			--システム日付取得
			SET @varDelTime=REPLACE(CONVERT(varchar,DATEADD(MINUTE,@numKeepTime*(-1),GETDATE()),120),'-','/')

			--2011/01/06 add start
			IF @numDelFlg = 2
				BEGIN
					SET @agstrQuery ='INSERT INTO ' + @varFileName + '_TMP SELECT * FROM ' + @varFileName + ' WHERE 作成日時 <= ''' + @varDelTime + ''''
					exec(@agstrQuery)
					IF @@error <> 0 GOTO Error_RollBack
				END
			--2011/01/06 add end

			SET @agstrQuery ='DELETE FROM ' + @varFileName + ' WHERE 作成日時 <= ''' + @varDelTime + ''''
			
			exec(@agstrQuery)
			IF @@error <> 0 GOTO Error_RollBack

			-- 次レコードの読み込み
			FETCH NEXT FROM csrHozon 
			--2011/01/06 edit
			--INTO @varFileName,@numKeepTime
			INTO @varFileName,@numKeepTime,@numDelFlg			
		END
	
		/* カーソルを閉じる */
		CLOSE csrHozon
		
		/* カーソルを削除 */
		DEALLOCATE csrHozon
	
	IF @@error <> 0 GOTO Error_RollBack

/*COMMIT TRANSACTION*/		/* コミット */
RETURN 0

/* エラー時処理 */
Error_RollBack:
/*	ROLLBACK TRANSACTIONN*/	/* ロールバック */
	RETURN 1
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

