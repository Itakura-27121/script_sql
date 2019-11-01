USE [aspit]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO





CREATE  TRIGGER [dbo].[TR_配送部門用配送休日設定更新]
ON 	[dbo].[M_配送部門用配送休日設定]
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_配送部門用配送休日設定更新
■	版数		:	001
■	機能概要	:	M_配送部門用配送休日設定変更時の履歴保持対応
■	備考		:
■	更新履歴	: 	2013/09/30 	新規作成 by 内田
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

	/* DELETEDテーブルからデータ取得 */
	INSERT INTO M_履歴_配送部門用配送休日設定
		(企業CD,配送部門CD,配送ﾊﾟﾀｰﾝCD,地区CD,店舗CD,第何曜日,曜日,ﾕｰｻﾞID,更新日付)	
	SELECT 企業CD,配送部門CD,配送ﾊﾟﾀｰﾝCD,地区CD,店舗CD,第何曜日,曜日,ﾕｰｻﾞID,更新日付
	FROM DELETED





GO

