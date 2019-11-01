
/****** Object:  Trigger [dbo].[TR_従業員別月別所定時間所定日数設定更新]    Script Date: 2014/11/07 11:15:41 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

DROP  TRIGGER [dbo].[TR_従業員別月別所定時間所定日数設定更新]
GO

CREATE  TRIGGER [dbo].[TR_従業員別月別所定時間所定日数設定更新]
ON 	[dbo].[M_従業員別月別所定時間所定日数設定]
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_従業員別月別所定時間所定日数設定更新
■	版数		:	001
■	機能概要	:	M_従業員別月別所定時間所定日数設定変更時の履歴保持対応
■	備考		:
■	更新履歴	: 	Rev 18.10.22 No.17_088 勤怠大改修PJ_2次 by 力久
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

	/* DELETEDテーブルからデータ取得 */
	INSERT INTO M_履歴_従業員別月別所定時間所定日数設定
		(    [企業CD]
  , [社員CD]
  , [年]
  , [年月]
  , [月所定時間]
  , [月所定日数]
  , [ﾕｰｻﾞID]
  , [更新日付]  )	
	SELECT   [企業CD]
  , [社員CD]
  , [年]
  , [年月]
  , [月所定時間]
  , [月所定日数]
  , [ﾕｰｻﾞID]
  , [更新日付] 
	FROM DELETED


GO

