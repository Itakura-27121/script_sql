SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_店舗仕入単価設定更新
GO


CREATE  TRIGGER TR_店舗仕入単価設定更新
ON 	M_店舗仕入単価設定
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_店舗仕入単価設定更新
■	版数		:	001
■	機能概要	:	M_店舗仕入単価設定変更時の履歴保持対応
■	備考		:
■	更新履歴	: 	2011/10/24 	新規作成 by 高木
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

	/* DELETEDテーブルからデータ取得 */
	INSERT INTO M_履歴_店舗仕入単価設定
		(企業CD, 仕入先CD, FCｵｰﾅｰ企業CD, 店舗CD, 大分類CD, 企業食材CD, 開始日, 終了日, UP率, UP額, 業者UP率
		, 業者UP額, 承認ｽﾃｰﾀｽ, 承認依頼ﾕｰｻﾞID, 承認依頼日付, 承認ﾕｰｻﾞID, 承認日付, ﾕｰｻﾞID, 更新日付)	
	SELECT 企業CD, 仕入先CD, FCｵｰﾅｰ企業CD, 店舗CD, 大分類CD, 企業食材CD, 開始日, 終了日, UP率, UP額, 業者UP率
		, 業者UP額, 承認ｽﾃｰﾀｽ, 承認依頼ﾕｰｻﾞID, 承認依頼日付, 承認ﾕｰｻﾞID, 承認日付, ﾕｰｻﾞID, 更新日付
	FROM DELETED


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

