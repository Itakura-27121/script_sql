SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_発注締時間_追加更新
GO


CREATE  TRIGGER TR_発注締時間_追加更新
ON 	M_発注締時間_追加
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_発注締時間_追加更新
■	版数		:	001
■	機能概要	:	M_発注締時間_追加変更時の履歴保持対応
■	備考		:
■	更新履歴	: 	2014/05/19 	新規作成 by 内田
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

	/* DELETEDテーブルからデータ取得 */
	INSERT INTO M_履歴_発注締時間_追加
		(企業CD,店舗CD,仕入先CD,営業所CD,発注曜日,発注日,当日納品区分,配送ﾊﾟﾀｰﾝCD,発注締時間,ﾕｰｻﾞID,更新日付)	
	SELECT 企業CD,店舗CD,仕入先CD,営業所CD,発注曜日,発注日,当日納品区分,配送ﾊﾟﾀｰﾝCD,発注締時間,ﾕｰｻﾞID,更新日付
	FROM DELETED


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
