SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  TRIGGER [dbo].[TR_割戻価格設定更新]
GO

CREATE  TRIGGER [dbo].[TR_割戻価格設定更新]
ON 	[dbo].[M_割戻価格設定]
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_割戻価格設定更新
■	版数		:	001
■	機能概要	:	M_割戻価格設定変更時の履歴保持対応
■	備考		:
■	更新履歴	: 	2018.1.12 	新規作成 by 藤本
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

	/* DELETEDテーブルからデータ取得 */
	INSERT 
	INTO M_履歴_割戻価格設定( 
	  [企業CD]
	  , [仕入先CD]
	  , [大分類CD]
	  , [企業食材CD]
	  , [業者食材CD]
	  , [開始日]
	  , [終了日]
	  , [価格設定]
	  , [価格]
	  , [ﾕｰｻﾞID]
	  , [更新日付]
	) 
	SELECT 
	    [企業CD]
	  , [仕入先CD]
	  , [大分類CD]
	  , [企業食材CD]
	  , [業者食材CD]
	  , [開始日]
	  , [終了日]
	  , [価格設定]
	  , [価格]
	  , [ﾕｰｻﾞID]
	  , [更新日付]
	FROM DELETED
	WHERE NOT EXISTS
	(SELECT *
	    FROM INSERTED
	  WHERE DELETED.[企業CD]     = INSERTED.[企業CD]
	    AND DELETED.[仕入先CD]   = INSERTED.[仕入先CD]
	    AND DELETED.[大分類CD]   = INSERTED.[大分類CD]
	    AND DELETED.[企業食材CD] = INSERTED.[企業食材CD]
	    AND DELETED.[業者食材CD] = INSERTED.[業者食材CD]
	    AND DELETED.[開始日]     = INSERTED.[開始日]
	    AND DELETED.[終了日]     = INSERTED.[終了日]
	    AND DELETED.[価格設定]   = INSERTED.[価格設定]
	    AND DELETED.[価格]       = INSERTED.[価格]
	    AND DELETED.[ﾕｰｻﾞID]     = INSERTED.[ﾕｰｻﾞID]
	    AND DELETED.[更新日付]   = INSERTED.[更新日付]
	)
GO

ALTER TABLE [dbo].[M_割戻価格設定] ENABLE TRIGGER [TR_割戻価格設定更新]
GO


