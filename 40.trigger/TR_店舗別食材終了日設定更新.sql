SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_店舗別食材終了日設定更新
GO


CREATE  TRIGGER TR_店舗別食材終了日設定更新
ON M_店舗別食材終了日設定
FOR INSERT,UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■ 関数名   : TR_店舗別食材終了日設定更新
■ 機能概要 : M_店舗別食材終了日設定変更時の履歴保持対応
■ 備考     : 
■ 更新履歴 : 2014/08/22 新規作成 by 吉村
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

    /* DELETEDテーブルからデータ取得 */
    INSERT INTO M_履歴_店舗別食材終了日設定
        ([企業CD],[店舗CD],[企業食材CD],[取扱終了日_発注仕入],[取扱終了日_在庫],[ﾕｰｻﾞID],[更新日付])
    SELECT [企業CD],[店舗CD],[企業食材CD],[取扱終了日_発注仕入],[取扱終了日_在庫],[ﾕｰｻﾞID],[更新日付]
    FROM DELETED
    

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
