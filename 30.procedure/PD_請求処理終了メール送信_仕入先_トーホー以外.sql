if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PD_請求処理終了メール送信_仕入先_トーホー以外]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PD_請求処理終了メール送信_仕入先_トーホー以外]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PD_請求処理終了メール送信_仕入先_トーホー以外

AS

BEGIN

/************************************************************************
 * オブジェクト : ストアドプロシージャ
 * 関数名       : dbo.PD_請求処理終了メール送信_仕入先_トーホー以外
 * 機能概要     : 請求処理終了後Ｌ_メールFに登録する
 * 引数         : 無し
 * 戻り値       : 無し
 * 備考         : 
 * 更新履歴     : Rev 23.5.10  V2A9-617 請求締処理の追加対応（s-1244） 新規作成 by 松尾
 ************************************************************************/
	
	/* ---------------------------------------- */  
	/* L_ﾒｰﾙＦへの登録処理                      */
	/* ---------------------------------------- */  
	--トランザクション
	BEGIN TRANSACTION	

	/* ---------------------------------------- */  
	/* ①タイトル部レコード登録                 */
	/* ---------------------------------------- */  
	INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
	VALUES ('ZZZ998', 'okyakusama-support.ml@f-aspit.com', 0,  '【請求締完了（仕入先_トーホー以外）】', 0)

	INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
	VALUES ('ZZZ998', 'okyakusama-support.ml@f-aspit.com', 1,  '請求処理終了（仕入先_トーホー以外）', 0)

	INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
	VALUES ('ZZZ998', 'okyakusama-support.ml@f-aspit.com', 99999,  '請求処理終了（仕入先_トーホー以外）', 0)

	INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
	VALUES ('ZZZ998', 'aspit_system.ml@f-aspit.com', 0,  '【請求締完了（仕入先_トーホー以外）】', 0)

	INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
	VALUES ('ZZZ998', 'aspit_system.ml@f-aspit.com', 1,  '請求処理終了（仕入先_トーホー以外）', 0)

	INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
	VALUES ('ZZZ998', 'aspit_system.ml@f-aspit.com', 99999,  '請求処理終了（仕入先_トーホー以外）', 0)

	INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
	VALUES ('ZZZ998', 'cosmic-aspitpj@cosmicb.co.jp', 0,  '【請求締完了（仕入先_トーホー以外）】', 0)

	INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
	VALUES ('ZZZ998', 'cosmic-aspitpj@cosmicb.co.jp', 1,  '請求処理終了（仕入先_トーホー以外）', 0)

	INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
	VALUES ('ZZZ998', 'cosmic-aspitpj@cosmicb.co.jp', 99999,  '請求処理終了（仕入先_トーホー以外）', 0)


	--コミット
	COMMIT TRANSACTION

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
