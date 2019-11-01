
/****** Object:  Trigger [dbo].[TR_勤怠基本勤務区分設定更新]    Script Date: 2014/11/07 11:15:04 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

DROP  TRIGGER [dbo].[TR_勤怠基本勤務区分設定更新]
GO

CREATE  TRIGGER [dbo].[TR_勤怠基本勤務区分設定更新]
ON 	[dbo].[M_勤怠基本勤務区分設定]
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_勤怠基本勤務区分設定更新
■	版数		:	001
■	機能概要	:	M_勤怠基本勤務区分設定変更時の履歴保持対応
■	備考		:
■	更新履歴	: Rev 18.10.22 	No.17_088 勤怠大改修PJ_2次 by 力久
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

	/* DELETEDテーブルからデータ取得 */
INSERT INTO M_履歴_勤怠基本勤務区分設定( 
[企業CD]
  , [区分]
  , [名称]
  , [種別]
  , [分類]
  , [略称]
  , [掛率]
  , [表示順]
  , [ﾕｰｻﾞID]
  , [更新日付] 
) 
SELECT [企業CD]
  , [区分]
  , [名称]
  , [種別]
  , [分類]
  , [略称]
  , [掛率]
  , [表示順]
  , [ﾕｰｻﾞID]
  , [更新日付] 
FROM DELETED

GO

