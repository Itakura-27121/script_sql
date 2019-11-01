
/****** Object:  Trigger [dbo].[TR_単価時間設定適用期間更新]    Script Date: 2014/11/07 11:15:04 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

DROP  TRIGGER [dbo].[TR_単価時間設定適用期間更新]
GO

CREATE  TRIGGER [dbo].[TR_単価時間設定適用期間更新]
ON 	[dbo].[M_単価時間設定適用期間]
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_単価時間設定適用期間更新
■	版数		:	001
■	機能概要	:	M_単価時間設定適用期間変更時の履歴保持対応
■	備考		:
■	更新履歴	: Rev 18.10.22 	No.17_088 勤怠大改修PJ_2次 by 力久
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

	/* DELETEDテーブルからデータ取得 */
INSERT INTO M_履歴_単価時間設定適用期間( 
[企業CD]
  , [業態CD]
  , [店舗CD]
  , [適用区分]
  , [適用期間NO]
  , [適用単位区分]
  , [適用範囲区分]
  , [適用開始日]
  , [適用終了日]
  , [ﾕｰｻﾞID]
  , [更新日付] 
) 
SELECT [企業CD]
  , [業態CD]
  , [店舗CD]
  , [適用区分]
  , [適用期間NO]
  , [適用単位区分]
  , [適用範囲区分]
  , [適用開始日]
  , [適用終了日]
  , [ﾕｰｻﾞID]
  , [更新日付] 
FROM DELETED

GO

