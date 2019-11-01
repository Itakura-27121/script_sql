SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_配送基本店舗更新
GO


CREATE  TRIGGER TR_配送基本店舗更新
ON 	M_配送基本店舗
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_配送基本店舗更新
■	版数		:	001
■	機能概要	:	M_配送基本店舗変更時の履歴保持対応
■	備考		:
■	更新履歴	: 	2007/04/13 	新規作成 by 山村
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

	/* DELETEDテーブルからデータ取得 */
	INSERT INTO M_履歴_配送基本店舗
		(企業CD,仕入先CD,店舗CD,当日納品区分,配送ﾊﾟﾀｰﾝCD,納品日1,納品日2,納品日3
		,納品日4,納品日5,納品日6,納品日7,ﾕｰｻﾞID,更新日付)	
	SELECT 企業CD,仕入先CD,店舗CD,当日納品区分,配送ﾊﾟﾀｰﾝCD,納品日1,納品日2,納品日3
		,納品日4,納品日5,納品日6,納品日7,ﾕｰｻﾞID,更新日付 
	FROM DELETED


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
