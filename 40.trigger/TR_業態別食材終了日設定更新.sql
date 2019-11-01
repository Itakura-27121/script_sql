SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

DROP  TRIGGER TR_業態別食材終了日設定更新
GO

CREATE  TRIGGER [dbo].[TR_業態別食材終了日設定更新]
ON [dbo].[M_業態別食材終了日設定]
FOR INSERT,UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■ 関数名   : TR_業態別食材終了日設定更新
■ 機能概要 : M_業態別食材終了日設定変更時の履歴保持対応
■ 備考     : 店舗を流用して作成
■ 更新履歴 : 2016/01/27 新規作成 by 八太
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

    /* DELETEDテーブルからデータ取得 */
    INSERT INTO M_履歴_業態別食材終了日設定
        ([企業CD],[業態CD],[企業食材CD],[取扱終了日_発注仕入],[取扱終了日_在庫],[ﾕｰｻﾞID],[更新日付])
    SELECT [企業CD],[業態CD],[企業食材CD],[取扱終了日_発注仕入],[取扱終了日_在庫],[ﾕｰｻﾞID],[更新日付]
    FROM DELETED

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
