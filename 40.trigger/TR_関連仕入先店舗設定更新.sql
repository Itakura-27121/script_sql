SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_関連仕入先店舗設定更新
GO


CREATE  TRIGGER TR_関連仕入先店舗設定更新
ON 	M_関連仕入先店舗設定
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_関連仕入先店舗設定更新
■	版数		:	001
■	機能概要	:	M_関連仕入先店舗設定変更時の履歴保持対応
■	備考		:
■	更新履歴	: 	2007/04/25 	新規作成 by 山村
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

	/* DELETEDテーブルからデータ取得 */
	INSERT INTO M_履歴_関連仕入先店舗設定
		(仕入先CD,関連仕入先CD,企業CD,店舗CD,営業所CD,ﾕｰｻﾞID,更新日付)	
	SELECT 仕入先CD,関連仕入先CD,企業CD,店舗CD,営業所CD,ﾕｰｻﾞID,更新日付
	FROM DELETED


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
