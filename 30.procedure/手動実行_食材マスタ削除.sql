if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[手動実行_食材マスタ削除]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[手動実行_食材マスタ削除]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE 手動実行_食材マスタ削除
	 @intKigyoCd	int		-- 企業CD
AS
BEGIN

/************************************************************************
 *  オブジェクト: ストアドプロシージャ
 *  関数名      : dbo.手動実行_食材マスタ削除
 *  機能概要    : 食材マスタ削除対象のレコードを各マスタから削除するプロシージャ
 *  引数        : intKigyoCd        : 企業CD
 *  戻値        : 成否
 *  備考        : [M_履歴_企業食材][M_履歴_業者企業食材]は今回削除した履歴だけが残るように最初に削除する
 *  更新履歴    : Rev 17.8.2   新規作成 by 松尾
 *              : Rev 17.11.8  食材中間テーブル対応 by 森川
 *              : Rev 19.6.11  M_業者企業食材はループで1件ずつ削除するように修正 by 土井
 *              :              削除対象テーブルを追加（M_業者企業食材_単価、M_履歴_業者企業食材_単価、TMP_*_1次承認）
 ************************************************************************/

	/* 作業_業者企業食材削除対象を参照した削除処理 */

	DELETE FROM [M_履歴_業者企業食材]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_業者企業食材削除対象]
		 WHERE [M_履歴_業者企業食材].[企業CD] = @intKigyoCd
		   AND [M_履歴_業者企業食材].[食材ID] = [作業_業者企業食材削除対象].[食材ID])
	

	DELETE FROM [M_仕入先追加配送ﾊﾟﾀｰﾝ]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_業者企業食材削除対象]
		 WHERE [M_仕入先追加配送ﾊﾟﾀｰﾝ].[企業CD] = @intKigyoCd
		   AND [M_仕入先追加配送ﾊﾟﾀｰﾝ].[食材ID] = [作業_業者企業食材削除対象].[食材ID])

	DELETE FROM [M_仕分ｸﾞﾙｰﾌﾟ設定]
		WHERE EXISTS
			(SELECT *
			 FROM  [作業_業者企業食材削除対象]
			 WHERE [M_仕分ｸﾞﾙｰﾌﾟ設定].[仕入先CD] = [作業_業者企業食材削除対象].[業者CD]
			   AND [M_仕分ｸﾞﾙｰﾌﾟ設定].[食材CD] = [作業_業者企業食材削除対象].[企業食材CD])

	DELETE FROM [M_小口仕入先商品関連付け]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_業者企業食材削除対象]
		 WHERE [M_小口仕入先商品関連付け].[企業CD] = @intKigyoCd
		   AND [M_小口仕入先商品関連付け].[企業CD] = [作業_業者企業食材削除対象].[企業CD]
		   AND [M_小口仕入先商品関連付け].[業者CD] = [作業_業者企業食材削除対象].[業者CD]
		   AND [M_小口仕入先商品関連付け].[企業食材CD] = [作業_業者企業食材削除対象].[企業食材CD]
		   AND [M_小口仕入先商品関連付け].[業者食材CD] = [作業_業者企業食材削除対象].[業者食材CD])

	DELETE FROM [M_店舗仕入単価設定]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_業者企業食材削除対象]
		 WHERE [M_店舗仕入単価設定].[企業CD] = @intKigyoCd
		   AND [M_店舗仕入単価設定].[企業CD] = [作業_業者企業食材削除対象].[企業CD]
		   AND [M_店舗仕入単価設定].[仕入先CD] = [作業_業者企業食材削除対象].[業者CD]
		   AND [M_店舗仕入単価設定].[企業食材CD] = [作業_業者企業食材削除対象].[企業食材CD])

	DELETE FROM [M_棚卸単位変換]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_業者企業食材削除対象]
		 WHERE [M_棚卸単位変換].[企業CD] = @intKigyoCd
		   AND [M_棚卸単位変換].[企業CD] = [作業_業者企業食材削除対象].[企業CD]
		   AND [M_棚卸単位変換].[仕入先CD] = [作業_業者企業食材削除対象].[業者CD]
		   AND [M_棚卸単位変換].[企業食材CD] = [作業_業者企業食材削除対象].[企業食材CD]
		   AND [M_棚卸単位変換].[業者食材CD] = [作業_業者企業食材削除対象].[業者食材CD])

    /* M_業者企業食材 関連テーブルは、1件ずつ削除するように変更 start */
	/*
	DELETE FROM [M_業者企業食材]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_業者企業食材削除対象]
		 WHERE [M_業者企業食材].[企業CD] = @intKigyoCd
		   AND [M_業者企業食材].[食材ID] = [作業_業者企業食材削除対象].[食材ID])
    */
    DECLARE @del_ShokuzaiID numeric(32,0)
    -- 削除対象の食材情報を取得
    DECLARE 業者企業食材削除対象_Cur CURSOR FOR
      SELECT 食材ID 
	    FROM 作業_業者企業食材削除対象 
	   WHERE 企業CD = @intKigyoCd

	OPEN 業者企業食材削除対象_Cur;
    -- 最初の1行目を取得して変数へセット
	FETCH NEXT FROM 業者企業食材削除対象_Cur 
	INTO @del_ShokuzaiID;
    -- データ数分ループ実行
	WHILE @@FETCH_STATUS = 0
	BEGIN
        -- 関連テーブルを削除（M_業者企業食材_単価、TMP_M_業者企業食材_1次承認、TMP_M_業者企業食材_単価_1次承認 を追加）
    	DELETE FROM [M_業者企業食材]
	    WHERE 食材ID = @del_ShokuzaiID

    	DELETE FROM [M_履歴_業者企業食材_単価]
	    WHERE 食材ID = @del_ShokuzaiID

    	DELETE FROM [M_業者企業食材_単価]
	    WHERE 食材ID = @del_ShokuzaiID

    	DELETE FROM [TMP_M_業者企業食材_1次承認]
	    WHERE 食材ID = @del_ShokuzaiID

    	DELETE FROM [TMP_M_業者企業食材_単価_1次承認]
	    WHERE 食材ID = @del_ShokuzaiID

        -- 次の行のデータを取得して変数へセット
		FETCH NEXT FROM 業者企業食材削除対象_Cur
        INTO @del_ShokuzaiID;
	END
    CLOSE 業者企業食材削除対象_Cur;
	DEALLOCATE 業者企業食材削除対象_Cur;
    /* M_業者企業食材 関連テーブルは、1件ずつ削除するように変更 end */

	DELETE FROM [M_業者企業食材_承認履歴]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_業者企業食材削除対象]
		 WHERE [M_業者企業食材_承認履歴].[企業CD] = @intKigyoCd
		   AND [M_業者企業食材_承認履歴].[企業CD] = [作業_業者企業食材削除対象].[企業CD]
		   AND [M_業者企業食材_承認履歴].[業者CD] = [作業_業者企業食材削除対象].[業者CD]
		   AND [M_業者企業食材_承認履歴].[企業食材CD] = [作業_業者企業食材削除対象].[企業食材CD]
		   AND [M_業者企業食材_承認履歴].[業者食材CD] = [作業_業者企業食材削除対象].[業者食材CD])

	DELETE FROM [M_物流ｾﾝﾀｰ取扱商品]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_業者企業食材削除対象]
		 WHERE [M_物流ｾﾝﾀｰ取扱商品].[企業CD] = @intKigyoCd
		   AND [M_物流ｾﾝﾀｰ取扱商品].[企業CD] = [作業_業者企業食材削除対象].[企業CD]
		   AND [M_物流ｾﾝﾀｰ取扱商品].[仕入先CD] = [作業_業者企業食材削除対象].[業者CD]
		   AND [M_物流ｾﾝﾀｰ取扱商品].[企業食材CD] = [作業_業者企業食材削除対象].[企業食材CD])

	DELETE FROM [M_配送部門追加配送ﾊﾟﾀｰﾝ]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_業者企業食材削除対象]
		 WHERE [M_配送部門追加配送ﾊﾟﾀｰﾝ].[企業CD] = @intKigyoCd
		   AND [M_配送部門追加配送ﾊﾟﾀｰﾝ].[企業CD] = [作業_業者企業食材削除対象].[企業CD]
		   AND [M_配送部門追加配送ﾊﾟﾀｰﾝ].[企業食材CD] = [作業_業者企業食材削除対象].[企業食材CD]
		   AND [M_配送部門追加配送ﾊﾟﾀｰﾝ].[業者食材CD] = [作業_業者企業食材削除対象].[業者食材CD]
		   AND [M_配送部門追加配送ﾊﾟﾀｰﾝ].[食材ID] = [作業_業者企業食材削除対象].[食材ID])

	DELETE FROM [M_食材在庫情報_卸]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_業者企業食材削除対象]
		 WHERE [M_食材在庫情報_卸].[企業CD] = @intKigyoCd
		   AND [M_食材在庫情報_卸].[企業CD] = [作業_業者企業食材削除対象].[企業CD]
		   AND [M_食材在庫情報_卸].[業者CD] = [作業_業者企業食材削除対象].[業者CD]
		   AND [M_食材在庫情報_卸].[業者食材CD] = [作業_業者企業食材削除対象].[業者食材CD])


	DELETE FROM [M_ﾛｹｰｼｮﾝ設定]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_業者企業食材削除対象]
		 WHERE [M_ﾛｹｰｼｮﾝ設定].[仕入先CD] = [作業_業者企業食材削除対象].[業者CD]
		   AND [M_ﾛｹｰｼｮﾝ設定].[業者食材CD] = [作業_業者企業食材削除対象].[業者食材CD])

	DELETE FROM [MK_業者企業食材削除履歴]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_業者企業食材削除対象]
		 WHERE [MK_業者企業食材削除履歴].[企業CD] = @intKigyoCd
		   AND [MK_業者企業食材削除履歴].[企業CD] = [作業_業者企業食材削除対象].[企業CD]
		   AND [MK_業者企業食材削除履歴].[食材ID] = [作業_業者企業食材削除対象].[食材ID])

	/* 作業_企業食材削除対象を参照した削除処理 */

	DELETE FROM [M_履歴_企業食材]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_企業食材削除対象]
		 WHERE [M_履歴_企業食材].[企業CD] = @intKigyoCd
		   AND [M_履歴_企業食材].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_履歴_企業食材].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])

	DELETE FROM [M_企業食材]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_企業食材削除対象]
		 WHERE [M_企業食材].[企業CD] = @intKigyoCd
		   AND [M_企業食材].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_企業食材].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])
	
	DELETE FROM [M_使用食材選択]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_企業食材削除対象]
		 WHERE [M_使用食材選択].[企業CD] = @intKigyoCd
		   AND [M_使用食材選択].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_使用食材選択].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])

	DELETE FROM [M_基本食材選択]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_企業食材削除対象]
		 WHERE [M_基本食材選択].[企業CD] = @intKigyoCd
		   AND [M_基本食材選択].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_基本食材選択].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])

	DELETE FROM [M_店舗別食材終了日設定]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_企業食材削除対象]
		 WHERE [M_店舗別食材終了日設定].[企業CD] = @intKigyoCd
		   AND [M_店舗別食材終了日設定].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_店舗別食材終了日設定].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])

	DELETE FROM [M_業態別食材終了日設定]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_企業食材削除対象]
		 WHERE [M_業態別食材終了日設定].[企業CD] = @intKigyoCd
		   AND [M_業態別食材終了日設定].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_業態別食材終了日設定].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])

	DELETE FROM [M_業態ｵｰﾀﾞﾌﾞｯｸ]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_企業食材削除対象]
		 WHERE [M_業態ｵｰﾀﾞﾌﾞｯｸ].[企業CD] = @intKigyoCd
		   AND [M_業態ｵｰﾀﾞﾌﾞｯｸ].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_業態ｵｰﾀﾞﾌﾞｯｸ].[食材CD] = [作業_企業食材削除対象].[企業食材CD])

	DELETE FROM [M_生産管理対象ﾒﾆｭｰ]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_企業食材削除対象]
		 WHERE [M_生産管理対象ﾒﾆｭｰ].[企業CD] = @intKigyoCd
		   AND [M_生産管理対象ﾒﾆｭｰ].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_生産管理対象ﾒﾆｭｰ].[持込み食材CD] = [作業_企業食材削除対象].[企業食材CD])

	DELETE FROM [M_食材企業単価一覧]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_企業食材削除対象]
		 WHERE [M_食材企業単価一覧].[企業CD] = @intKigyoCd
		   AND [M_食材企業単価一覧].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_食材企業単価一覧].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])

	DELETE FROM [M_食材別発注制限設定]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_企業食材削除対象]
		 WHERE [M_食材別発注制限設定].[企業CD] = @intKigyoCd
		   AND [M_食材別発注制限設定].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_食材別発注制限設定].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])

	DELETE FROM [M_食材在庫情報]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_企業食材削除対象]
		 WHERE [M_食材在庫情報].[企業CD] = @intKigyoCd
		   AND [M_食材在庫情報].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_食材在庫情報].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])

	DELETE FROM [M_食材地区単価]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_企業食材削除対象]
		 WHERE [M_食材地区単価].[企業CD] = @intKigyoCd
		   AND [M_食材地区単価].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_食材地区単価].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])

	DELETE FROM [M_食材地区単価一覧]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_企業食材削除対象]
		 WHERE [M_食材地区単価一覧].[企業CD] = @intKigyoCd
		   AND [M_食材地区単価一覧].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_食材地区単価一覧].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])

	DELETE FROM [M_食材店舗単価]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_企業食材削除対象]
		 WHERE [M_食材店舗単価].[企業CD] = @intKigyoCd
		   AND [M_食材店舗単価].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_食材店舗単価].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])

	DELETE FROM [M_食材店舗単価一覧]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_企業食材削除対象]
		 WHERE [M_食材店舗単価一覧].[企業CD] = @intKigyoCd
		   AND [M_食材店舗単価一覧].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_食材店舗単価一覧].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])

	DELETE FROM [M_食材管理設定]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_企業食材削除対象]
		 WHERE [M_食材管理設定].[企業CD] = @intKigyoCd
		   AND [M_食材管理設定].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_食材管理設定].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])

	DELETE FROM [M_ｵｰﾀﾞﾌﾞｯｸ]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_企業食材削除対象]
		 WHERE [M_ｵｰﾀﾞﾌﾞｯｸ].[企業CD] = @intKigyoCd
		   AND [M_ｵｰﾀﾞﾌﾞｯｸ].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_ｵｰﾀﾞﾌﾞｯｸ].[食材CD] = [作業_企業食材削除対象].[企業食材CD])


	DELETE FROM [MK_企業食材削除履歴]
	WHERE EXISTS
		(SELECT *
		 FROM  [作業_企業食材削除対象]
		 WHERE [MK_企業食材削除履歴].[企業CD] = @intKigyoCd
		   AND [MK_企業食材削除履歴].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [MK_企業食材削除履歴].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])

	/* 食材中間テーブル対応（業者企業食材の削除を加味してM_食材〇〇単価一覧.仕入先CDを更新）*/

	UPDATE M_食材企業単価一覧
	SET
	  仕入先CD = ISNULL(M_業者企業食材.業者CD,0) 
	FROM M_食材企業単価一覧
	 LEFT JOIN M_業者企業食材
	  ON M_業者企業食材.食材ID = M_食材企業単価一覧.食材ID
	WHERE M_食材企業単価一覧.企業CD = @intKigyoCd
	  AND M_食材企業単価一覧.食材ID <> 0

	UPDATE M_食材地区単価一覧
	SET
	  仕入先CD = ISNULL(M_業者企業食材.業者CD,0) 
	FROM M_食材地区単価一覧
	 LEFT JOIN M_業者企業食材
	  ON M_業者企業食材.食材ID = M_食材地区単価一覧.食材ID
	WHERE M_食材地区単価一覧.企業CD = @intKigyoCd

	UPDATE M_食材店舗単価一覧
	SET
	  仕入先CD = ISNULL(M_業者企業食材.業者CD,0) 
	FROM M_食材店舗単価一覧
	 LEFT JOIN M_業者企業食材
	  ON M_業者企業食材.食材ID = M_食材店舗単価一覧.食材ID
	WHERE M_食材店舗単価一覧.企業CD = @intKigyoCd





END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
