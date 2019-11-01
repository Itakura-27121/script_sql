if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PH_発注締_２重更新チェック]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PH_発注締_２重更新チェック]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE  PROCEDURE [dbo].[PH_発注締_２重更新チェック]

AS

/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		: PH_発注締_２重更新チェック
■	版数		: 1
■	機能概要	: ２重更新チェックにひっかかった場合Ｌ_メールFに登録する
■	引数		: 無し
■	戻り値		: 無し
■	備考		:
■	更新履歴	: Rev 14.10.16 	新規作成 by 土井
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

SET NoCount ON

/*------------------*/
/*  定  義          */
/*------------------*/

DECLARE @intError	int			--エラーコード


--トランザクション
BEGIN TRANSACTION	

        /* ---------------------------------------- */  
        /* L_ﾒｰﾙＦへの登録処理                      */
        /* ---------------------------------------- */  
		INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
        VALUES ('ZZZ998', 'err-aspit@cosmicb.co.jp', 0,  '～発注締め処理を確認してください ～', 0)
		SET @intError = @@error
		IF @intError <> 0 GOTO Error_Proc

        INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
        VALUES ('ZZZ998', 'err-aspit@cosmicb.co.jp', 1,  'THP290で２重更新が発生しています。', 0)
		SET @intError = @@error
		IF @intError <> 0 GOTO Error_Proc

        INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
        VALUES ('ZZZ998', 'err-aspit@cosmicb.co.jp', 2,  'GHP300を手動で実行してください。', 0)
		SET @intError = @@error
		IF @intError <> 0 GOTO Error_Proc

        INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
        VALUES ('ZZZ998', 'err-aspit@cosmicb.co.jp', 3,  '詳しくは「d$\SRC\ASPIT\BATCH_ORDER\発注締処理を確認してください＿対応法.TXT」', 0)
		SET @intError = @@error
		IF @intError <> 0 GOTO Error_Proc

        INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
        VALUES ('ZZZ998', 'err-aspit@cosmicb.co.jp', 4,  'を見てください！！', 0)
		SET @intError = @@error
		IF @intError <> 0 GOTO Error_Proc

        INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
        VALUES ('ZZZ998', 'err-aspit@cosmicb.co.jp', 99999,  '', 0)
		SET @intError = @@error
		IF @intError <> 0 GOTO Error_Proc

--コミット
COMMIT TRANSACTION
RETURN 0


/* エラー時処理 */
Error_Proc:
	--ロールバック
	ROLLBACK TRANSACTION
	RETURN 1


GO
SET QUOTED_IDENTIFIER OFF 
GO

SET ANSI_NULLS ON 
GO


