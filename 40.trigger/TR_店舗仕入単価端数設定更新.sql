SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_店舗仕入単価端数設定更新
GO


CREATE  TRIGGER TR_店舗仕入単価端数設定更新
ON 	M_店舗仕入単価端数設定
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_店舗仕入単価端数設定更新
■	版数		:	001
■	機能概要	:	M_店舗仕入単価端数設定変更時の履歴保持対応
■	備考		:
■	更新履歴	: 	2011/10/14 	新規作成 by 高木
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

	/* DELETEDテーブルからデータ取得 */
	INSERT INTO M_履歴_店舗仕入単価端数設定
		(企業CD, FCｵｰﾅｰ企業CD, 端数桁数, 端数処理区分, ﾕｰｻﾞID, 更新日付)	
	SELECT 企業CD, FCｵｰﾅｰ企業CD, 端数桁数, 端数処理区分, ﾕｰｻﾞID, 更新日付
	FROM DELETED


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

