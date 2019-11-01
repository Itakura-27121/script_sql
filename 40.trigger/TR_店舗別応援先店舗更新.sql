
/****** Object:  Trigger [dbo].[TR_店舗別応援先店舗更新]    Script Date: 2014/11/07 11:15:41 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

DROP  TRIGGER [dbo].[TR_店舗別応援先店舗更新]
GO

CREATE  TRIGGER [dbo].[TR_店舗別応援先店舗更新]
ON 	[dbo].[M_店舗別応援先店舗]
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_店舗別応援先店舗更新
■	版数		:	001
■	機能概要	:	M_店舗別応援先店舗変更時の履歴保持対応
■	備考		:
■	更新履歴	: 	Rev 18.10.22 No.17_088 勤怠大改修PJ_2次 by 力久
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

	/* DELETEDテーブルからデータ取得 */
	INSERT INTO M_履歴_店舗別応援先店舗
		(    [企業CD]
  , [店舗CD]
  , [応援先店舗CD]
  , [応援交通費]
  , [交通費支払元]
  , [単価UP設定]
  , [単価UP設定区分]
  , [ﾕｰｻﾞID]
  , [更新日付]  )	
	SELECT   [企業CD]
  , [店舗CD]
  , [応援先店舗CD]
  , [応援交通費]
  , [交通費支払元]
  , [単価UP設定]
  , [単価UP設定区分]
  , [ﾕｰｻﾞID]
  , [更新日付] 
	FROM DELETED


GO

