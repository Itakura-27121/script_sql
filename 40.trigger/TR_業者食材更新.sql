SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_業者食材更新
GO


CREATE  TRIGGER TR_業者食材更新
ON 	M_業者食材
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_業者食材更新
■	版数		:	001
■	機能概要	:	M_業者食材変更時の履歴保持対応
■	備考		:
■	更新履歴	: 	2010/08/16 	新規作成 by doi
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

	/* DELETEDテーブルからデータ取得 */
	INSERT INTO M_履歴_業者食材
		(業者CD,業者食材CD,ＪＡＮコード,業者食材名称,業者食材ｶﾅ名称,規格,規格ｶﾅ名称
		,取扱開始日,取扱終了日,単価単位,発注単位,発注入数,消費税区分,発注区分,物流区分
		,諸口区分,相場品区分,仕入価格,売価,商品情報管理区分,ﾕｰｻﾞID,更新日付)
	SELECT 業者CD,業者食材CD,ＪＡＮコード,業者食材名称,業者食材ｶﾅ名称,規格,規格ｶﾅ名称
		,取扱開始日,取扱終了日,単価単位,発注単位,発注入数,消費税区分,発注区分,物流区分
		,諸口区分,相場品区分,仕入価格,売価,商品情報管理区分,ﾕｰｻﾞID,更新日付
	FROM DELETED


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

