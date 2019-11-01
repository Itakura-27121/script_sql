SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_食材在庫情報_卸
GO


CREATE  TRIGGER TR_食材在庫情報_卸
ON 	M_食材在庫情報_卸
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_食材在庫情報_卸
■	版数		:	001
■	機能概要	:	M_食材在庫情報_卸変更時の履歴保持対応
■	備考		:
■	更新履歴	: 	2010/10/04 	新規作成 by 神田
■	           	: 	2011/04/07 	『警告数』追加 by 西野
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

	/* DELETEDテーブルからデータ取得 */
	INSERT INTO M_履歴_食材在庫情報_卸
		(業者CD,業者食材CD,企業CD,在庫管理区分1,在庫管理区分2,特売区分,在庫管理単位
		,在庫管理期間開始日,在庫管理期間終了日,賞味期間,出荷可能期限,引当残数ﾁｪｯｸ,警告数,ﾕｰｻﾞID,更新日付)
	SELECT 業者CD,業者食材CD,企業CD,在庫管理区分1,在庫管理区分2,特売区分,在庫管理単位
		,在庫管理期間開始日,在庫管理期間終了日,賞味期間,出荷可能期限,引当残数ﾁｪｯｸ,警告数,ﾕｰｻﾞID,更新日付
	FROM DELETED


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
