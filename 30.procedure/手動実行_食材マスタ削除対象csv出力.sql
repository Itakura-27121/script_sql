if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[手動実行_食材マスタ削除対象csv出力]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[手動実行_食材マスタ削除対象csv出力]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE 手動実行_食材マスタ削除対象csv出力
	 @intKigyoCd	int		-- 企業CD
AS
BEGIN

/************************************************************************
 *  オブジェクト: ストアドプロシージャ
 *  関数名      : dbo.手動実行_食材マスタ削除対象csv出力
 *  機能概要    : W_食材マスタ削除対象のバックアップをcsv出力するプロシージャ
 *  引数        : 
 *  戻値        : 成否
 *  備考        : 
 *  更新履歴    : Rev 17.8.2   新規作成 by 松尾
 *              : Rev 19.6.11  出力テーブルを追加（M_業者企業食材_単価、M_履歴_業者企業食材_単価、TMP_*_1次承認） by tamura
 ************************************************************************/

 /* 拡張構成オプションの有効化 */
EXEC sp_configure 'show advanced options', 1
RECONFIGURE
/* xp_cmdshell の有効化 */
EXEC sp_configure 'xp_cmdshell', 1
RECONFIGURE

	DECLARE @bcpCmd varchar(8000)	-- BCPコマンド
	DECLARE @filePath varchar(256)	-- 出力先ファイルパス
	DECLARE @timeStamp varchar(32)	-- タイムスタンプ
	DECLARE @fileName varchar(128)	-- 出力ファイル名
	DECLARE @sql varchar(8000)		-- 出力対象抽出SQL
	DECLARE @deleteCount int		-- 件数カウント
	
	SET @filePath = 'D:\Cosmic\Data_Bkup\'
	SET @timeStamp = CONVERT(varchar, GETDATE(), 112) + REPLACE(CONVERT(varchar, GETDATE(), 108), ':', '')

	/* M_FDB商品関連⇒削除対象外 */

	/* M_FDB商品関連_企業⇒削除対象外 */

	/* M_FDB栄養成分単位変換⇒削除対象外 */
	

	/* M_仕入先追加配送ﾊﾟﾀｰﾝ */
	SELECT @deleteCount = COUNT(*) FROM [M_仕入先追加配送ﾊﾟﾀｰﾝ]
	WHERE EXISTS
		(SELECT * FROM [作業_業者企業食材削除対象]
		 WHERE [M_仕入先追加配送ﾊﾟﾀｰﾝ].[企業CD] = @intKigyoCd
		   AND [M_仕入先追加配送ﾊﾟﾀｰﾝ].[食材ID] = [作業_業者企業食材削除対象].[食材ID])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_仕入先追加配送ﾊﾟﾀｰﾝ-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_仕入先追加配送ﾊﾟﾀｰﾝ]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_業者企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_仕入先追加配送ﾊﾟﾀｰﾝ].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_仕入先追加配送ﾊﾟﾀｰﾝ].[食材ID] = aspit.dbo.[作業_業者企業食材削除対象].[食材ID])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_仕入先発注_オーダーブック⇒削除対象外 */
	

	/* M_仕分ｸﾞﾙｰﾌﾟ設定 */
	SELECT @deleteCount = COUNT(*) FROM [M_仕分ｸﾞﾙｰﾌﾟ設定]
	WHERE EXISTS
		(SELECT * FROM [作業_業者企業食材削除対象]
		 WHERE [M_仕分ｸﾞﾙｰﾌﾟ設定].[仕入先CD] = [作業_業者企業食材削除対象].[業者CD]
		   AND [M_仕分ｸﾞﾙｰﾌﾟ設定].[食材CD] = [作業_業者企業食材削除対象].[企業食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_仕分ｸﾞﾙｰﾌﾟ設定-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_仕分ｸﾞﾙｰﾌﾟ設定]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_業者企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_仕分ｸﾞﾙｰﾌﾟ設定].[仕入先CD] = aspit.dbo.[作業_業者企業食材削除対象].[業者CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_仕分ｸﾞﾙｰﾌﾟ設定].[食材CD] = aspit.dbo.[作業_業者企業食材削除対象].[企業食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_企業仕入先⇒削除対象外 */
	

	/* M_小口仕入先商品関連付け */
	SELECT @deleteCount = COUNT(*) FROM [M_小口仕入先商品関連付け]
	WHERE EXISTS
		(SELECT * FROM [作業_業者企業食材削除対象]
		 WHERE [M_小口仕入先商品関連付け].[企業CD] = @intKigyoCd
		   AND [M_小口仕入先商品関連付け].[企業CD] = [作業_業者企業食材削除対象].[企業CD]
		   AND [M_小口仕入先商品関連付け].[業者CD] = [作業_業者企業食材削除対象].[業者CD]
		   AND [M_小口仕入先商品関連付け].[企業食材CD] = [作業_業者企業食材削除対象].[企業食材CD]
		   AND [M_小口仕入先商品関連付け].[業者食材CD] = [作業_業者企業食材削除対象].[業者食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_小口仕入先商品関連付け-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_小口仕入先商品関連付け]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_業者企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_小口仕入先商品関連付け].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_小口仕入先商品関連付け].[企業CD] = aspit.dbo.[作業_業者企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_小口仕入先商品関連付け].[業者CD] = aspit.dbo.[作業_業者企業食材削除対象].[業者CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_小口仕入先商品関連付け].[企業食材CD] = aspit.dbo.[作業_業者企業食材削除対象].[企業食材CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_小口仕入先商品関連付け].[業者食材CD] = aspit.dbo.[作業_業者企業食材削除対象].[業者食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_店舗仕入単価設定 */
	SELECT @deleteCount = COUNT(*) FROM [M_店舗仕入単価設定]
	WHERE EXISTS
		(SELECT * FROM [作業_業者企業食材削除対象]
		 WHERE [M_店舗仕入単価設定].[企業CD] = @intKigyoCd
		   AND [M_店舗仕入単価設定].[企業CD] = [作業_業者企業食材削除対象].[企業CD]
		   AND [M_店舗仕入単価設定].[仕入先CD] = [作業_業者企業食材削除対象].[業者CD]
		   AND [M_店舗仕入単価設定].[企業食材CD] = [作業_業者企業食材削除対象].[企業食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_店舗仕入単価設定-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_店舗仕入単価設定]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_業者企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_店舗仕入単価設定].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_店舗仕入単価設定].[企業CD] = aspit.dbo.[作業_業者企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_店舗仕入単価設定].[仕入先CD] = aspit.dbo.[作業_業者企業食材削除対象].[業者CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_店舗仕入単価設定].[企業食材CD] = aspit.dbo.[作業_業者企業食材削除対象].[企業食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_棚卸単位変換 */
	SELECT @deleteCount = COUNT(*) FROM [M_棚卸単位変換]
	WHERE EXISTS
		(SELECT * FROM [作業_業者企業食材削除対象]
		 WHERE [M_棚卸単位変換].[企業CD] = @intKigyoCd
		   AND [M_棚卸単位変換].[企業CD] = [作業_業者企業食材削除対象].[企業CD]
		   AND [M_棚卸単位変換].[仕入先CD] = [作業_業者企業食材削除対象].[業者CD]
		   AND [M_棚卸単位変換].[企業食材CD] = [作業_業者企業食材削除対象].[企業食材CD]
		   AND [M_棚卸単位変換].[業者食材CD] = [作業_業者企業食材削除対象].[業者食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_棚卸単位変換-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_棚卸単位変換]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_業者企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_棚卸単位変換].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_棚卸単位変換].[企業CD] = aspit.dbo.[作業_業者企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_棚卸単位変換].[仕入先CD] = aspit.dbo.[作業_業者企業食材削除対象].[業者CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_棚卸単位変換].[企業食材CD] = aspit.dbo.[作業_業者企業食材削除対象].[企業食材CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_棚卸単位変換].[業者食材CD] = aspit.dbo.[作業_業者企業食材削除対象].[業者食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_業者企業食材 */
	SELECT @deleteCount = COUNT(*) FROM [M_業者企業食材]
	WHERE EXISTS
		(SELECT * FROM [作業_業者企業食材削除対象]
		 WHERE [M_業者企業食材].[企業CD] = @intKigyoCd
		   AND [M_業者企業食材].[企業CD] = [作業_業者企業食材削除対象].[企業CD]
		   AND [M_業者企業食材].[食材ID] = [作業_業者企業食材削除対象].[食材ID])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_業者企業食材-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_業者企業食材]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_業者企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_業者企業食材].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_業者企業食材].[食材ID] = aspit.dbo.[作業_業者企業食材削除対象].[食材ID])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_業者企業食材_承認履歴 */
	SELECT @deleteCount = COUNT(*) FROM [M_業者企業食材_承認履歴]
	WHERE EXISTS
		(SELECT * FROM [作業_業者企業食材削除対象]
		 WHERE [M_業者企業食材_承認履歴].[企業CD] = @intKigyoCd
		   AND [M_業者企業食材_承認履歴].[企業CD] = [作業_業者企業食材削除対象].[企業CD]
		   AND [M_業者企業食材_承認履歴].[業者CD] = [作業_業者企業食材削除対象].[業者CD]
		   AND [M_業者企業食材_承認履歴].[企業食材CD] = [作業_業者企業食材削除対象].[企業食材CD]
		   AND [M_業者企業食材_承認履歴].[業者食材CD] = [作業_業者企業食材削除対象].[業者食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_業者企業食材_承認履歴-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_業者企業食材_承認履歴]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_業者企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_業者企業食材_承認履歴].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_業者企業食材_承認履歴].[企業CD] = aspit.dbo.[作業_業者企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_業者企業食材_承認履歴].[業者CD] = aspit.dbo.[作業_業者企業食材削除対象].[業者CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_業者企業食材_承認履歴].[企業食材CD] = aspit.dbo.[作業_業者企業食材削除対象].[企業食材CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_業者企業食材_承認履歴].[業者食材CD] = aspit.dbo.[作業_業者企業食材削除対象].[業者食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_物流ｾﾝﾀｰ取扱商品 */
	SELECT @deleteCount = COUNT(*) FROM [M_物流ｾﾝﾀｰ取扱商品]
	WHERE EXISTS
		(SELECT * FROM [作業_業者企業食材削除対象]
		 WHERE [M_物流ｾﾝﾀｰ取扱商品].[企業CD] = @intKigyoCd
		   AND [M_物流ｾﾝﾀｰ取扱商品].[企業CD] = [作業_業者企業食材削除対象].[企業CD]
		   AND [M_物流ｾﾝﾀｰ取扱商品].[仕入先CD] = [作業_業者企業食材削除対象].[業者CD]
		   AND [M_物流ｾﾝﾀｰ取扱商品].[企業食材CD] = [作業_業者企業食材削除対象].[企業食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_物流ｾﾝﾀｰ取扱商品-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_物流ｾﾝﾀｰ取扱商品]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_業者企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_物流ｾﾝﾀｰ取扱商品].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_物流ｾﾝﾀｰ取扱商品].[企業CD] = aspit.dbo.[作業_業者企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_物流ｾﾝﾀｰ取扱商品].[仕入先CD] = aspit.dbo.[作業_業者企業食材削除対象].[業者CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_物流ｾﾝﾀｰ取扱商品].[企業食材CD] = aspit.dbo.[作業_業者企業食材削除対象].[企業食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_配送部門追加配送ﾊﾟﾀｰﾝ */
	SELECT @deleteCount = COUNT(*) FROM [M_配送部門追加配送ﾊﾟﾀｰﾝ]
	WHERE EXISTS
		(SELECT * FROM [作業_業者企業食材削除対象]
		 WHERE [M_配送部門追加配送ﾊﾟﾀｰﾝ].[企業CD] = @intKigyoCd
		   AND [M_配送部門追加配送ﾊﾟﾀｰﾝ].[企業CD] = [作業_業者企業食材削除対象].[企業CD]
		   AND [M_配送部門追加配送ﾊﾟﾀｰﾝ].[企業食材CD] = [作業_業者企業食材削除対象].[企業食材CD]
		   AND [M_配送部門追加配送ﾊﾟﾀｰﾝ].[業者食材CD] = [作業_業者企業食材削除対象].[業者食材CD]
		   AND [M_配送部門追加配送ﾊﾟﾀｰﾝ].[食材ID] = [作業_業者企業食材削除対象].[食材ID])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_配送部門追加配送ﾊﾟﾀｰﾝ-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_配送部門追加配送ﾊﾟﾀｰﾝ]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_業者企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_配送部門追加配送ﾊﾟﾀｰﾝ].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_配送部門追加配送ﾊﾟﾀｰﾝ].[企業CD] = aspit.dbo.[作業_業者企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_配送部門追加配送ﾊﾟﾀｰﾝ].[企業食材CD] = aspit.dbo.[作業_業者企業食材削除対象].[企業食材CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_配送部門追加配送ﾊﾟﾀｰﾝ].[業者食材CD] = aspit.dbo.[作業_業者企業食材削除対象].[業者食材CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_配送部門追加配送ﾊﾟﾀｰﾝ].[食材ID] = aspit.dbo.[作業_業者企業食材削除対象].[食材ID])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_食材在庫情報_卸 */
	SELECT @deleteCount = COUNT(*) FROM [M_食材在庫情報_卸]
	WHERE EXISTS
		(SELECT * FROM [作業_業者企業食材削除対象]
		 WHERE [M_食材在庫情報_卸].[企業CD] = @intKigyoCd
		   AND [M_食材在庫情報_卸].[企業CD] = [作業_業者企業食材削除対象].[企業CD]
		   AND [M_食材在庫情報_卸].[業者CD] = [作業_業者企業食材削除対象].[業者CD]
		   AND [M_食材在庫情報_卸].[業者食材CD] = [作業_業者企業食材削除対象].[業者食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_食材在庫情報_卸-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_食材在庫情報_卸]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_業者企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_食材在庫情報_卸].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_食材在庫情報_卸].[企業CD] = aspit.dbo.[作業_業者企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_食材在庫情報_卸].[業者CD] = aspit.dbo.[作業_業者企業食材削除対象].[業者CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_食材在庫情報_卸].[業者食材CD] = aspit.dbo.[作業_業者企業食材削除対象].[業者食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_ｶﾛﾘｰ⇒削除対象外 */

	/* M_ﾛｹｰｼｮﾝ設定 */
	SELECT @deleteCount = COUNT(*) FROM [M_ﾛｹｰｼｮﾝ設定]
	WHERE EXISTS
		(SELECT * FROM [作業_業者企業食材削除対象]
		 WHERE [M_ﾛｹｰｼｮﾝ設定].[仕入先CD] = [作業_業者企業食材削除対象].[業者CD]
		   AND [M_ﾛｹｰｼｮﾝ設定].[業者食材CD] = [作業_業者企業食材削除対象].[業者食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_ﾛｹｰｼｮﾝ設定-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_ﾛｹｰｼｮﾝ設定]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_業者企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_ﾛｹｰｼｮﾝ設定].[仕入先CD] = aspit.dbo.[作業_業者企業食材削除対象].[業者CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_ﾛｹｰｼｮﾝ設定].[業者食材CD] = aspit.dbo.[作業_業者企業食材削除対象].[業者食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* MK_業者企業食材削除履歴 */
	SELECT @deleteCount = COUNT(*) FROM [MK_業者企業食材削除履歴]
	WHERE EXISTS
		(SELECT * FROM [作業_業者企業食材削除対象]
		 WHERE [MK_業者企業食材削除履歴].[企業CD] = @intKigyoCd
		   AND [MK_業者企業食材削除履歴].[企業CD] = [作業_業者企業食材削除対象].[企業CD]
		   AND [MK_業者企業食材削除履歴].[食材ID] = [作業_業者企業食材削除対象].[食材ID])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'MK_業者企業食材削除履歴-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[MK_業者企業食材削除履歴]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_業者企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[MK_業者企業食材削除履歴].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[MK_業者企業食材削除履歴].[企業CD] = aspit.dbo.[作業_業者企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[MK_業者企業食材削除履歴].[食材ID] = aspit.dbo.[作業_業者企業食材削除対象].[食材ID])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_履歴_業者企業食材 */
	SELECT @deleteCount = COUNT(*) FROM [M_履歴_業者企業食材]
	WHERE EXISTS
		(SELECT * FROM [作業_業者企業食材削除対象]
		 WHERE [M_履歴_業者企業食材].[企業CD] = @intKigyoCd
		   AND [M_履歴_業者企業食材].[企業CD] = [作業_業者企業食材削除対象].[企業CD]
		   AND [M_履歴_業者企業食材].[食材ID] = [作業_業者企業食材削除対象].[食材ID])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_履歴_業者企業食材-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_履歴_業者企業食材]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_業者企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_履歴_業者企業食材].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_履歴_業者企業食材].[企業CD] = aspit.dbo.[作業_業者企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_履歴_業者企業食材].[食材ID] = aspit.dbo.[作業_業者企業食材削除対象].[食材ID])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END


	/* M_企業食材 */
	SELECT @deleteCount = COUNT(*) FROM [M_企業食材]
	WHERE EXISTS
		(SELECT * FROM [作業_企業食材削除対象]
		 WHERE [M_企業食材].[企業CD] = @intKigyoCd
		   AND [M_企業食材].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_企業食材].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_企業食材-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_企業食材]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_企業食材].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_企業食材].[企業CD] = aspit.dbo.[作業_企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_企業食材].[企業食材CD] = aspit.dbo.[作業_企業食材削除対象].[企業食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_使用食材選択 */
	SELECT @deleteCount = COUNT(*) FROM [M_使用食材選択]
	WHERE EXISTS
		(SELECT * FROM [作業_企業食材削除対象]
		 WHERE [M_使用食材選択].[企業CD] = @intKigyoCd
		   AND [M_使用食材選択].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_使用食材選択].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_使用食材選択-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_使用食材選択]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_使用食材選択].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_使用食材選択].[企業CD] = aspit.dbo.[作業_企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_使用食材選択].[企業食材CD] = aspit.dbo.[作業_企業食材削除対象].[企業食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_基本食材選択 */
	SELECT @deleteCount = COUNT(*) FROM [M_基本食材選択]
	WHERE EXISTS
		(SELECT * FROM [作業_企業食材削除対象]
		 WHERE [M_基本食材選択].[企業CD] = @intKigyoCd
		   AND [M_基本食材選択].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_基本食材選択].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_基本食材選択-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_基本食材選択]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_基本食材選択].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_基本食材選択].[企業CD] = aspit.dbo.[作業_企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_基本食材選択].[企業食材CD] = aspit.dbo.[作業_企業食材削除対象].[企業食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_店舗別食材終了日設定 */
	SELECT @deleteCount = COUNT(*) FROM [M_店舗別食材終了日設定]
	WHERE EXISTS
		(SELECT * FROM [作業_企業食材削除対象]
		 WHERE [M_店舗別食材終了日設定].[企業CD] = @intKigyoCd
		   AND [M_店舗別食材終了日設定].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_店舗別食材終了日設定].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_店舗別食材終了日設定-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_店舗別食材終了日設定]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_店舗別食材終了日設定].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_店舗別食材終了日設定].[企業CD] = aspit.dbo.[作業_企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_店舗別食材終了日設定].[企業食材CD] = aspit.dbo.[作業_企業食材削除対象].[企業食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_店舗ﾚｼﾋﾟ⇒削除対象外 */

	/* M_業態別食材終了日設定 */
	SELECT @deleteCount = COUNT(*) FROM [M_業態別食材終了日設定]
	WHERE EXISTS
		(SELECT * FROM [作業_企業食材削除対象]
		 WHERE [M_業態別食材終了日設定].[企業CD] = @intKigyoCd
		   AND [M_業態別食材終了日設定].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_業態別食材終了日設定].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_業態別食材終了日設定-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_業態別食材終了日設定]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_業態別食材終了日設定].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_業態別食材終了日設定].[企業CD] = aspit.dbo.[作業_企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_業態別食材終了日設定].[企業食材CD] = aspit.dbo.[作業_企業食材削除対象].[企業食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_業態ｵｰﾀﾞﾌﾞｯｸ */
	SELECT @deleteCount = COUNT(*) FROM [M_業態ｵｰﾀﾞﾌﾞｯｸ]
	WHERE EXISTS
		(SELECT * FROM [作業_企業食材削除対象]
		 WHERE [M_業態ｵｰﾀﾞﾌﾞｯｸ].[企業CD] = @intKigyoCd
		   AND [M_業態ｵｰﾀﾞﾌﾞｯｸ].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_業態ｵｰﾀﾞﾌﾞｯｸ].[食材CD] = [作業_企業食材削除対象].[企業食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_業態ｵｰﾀﾞﾌﾞｯｸ-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_業態ｵｰﾀﾞﾌﾞｯｸ]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_業態ｵｰﾀﾞﾌﾞｯｸ].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_業態ｵｰﾀﾞﾌﾞｯｸ].[企業CD] = aspit.dbo.[作業_企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_業態ｵｰﾀﾞﾌﾞｯｸ].[食材CD] = aspit.dbo.[作業_企業食材削除対象].[企業食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_生産管理対象ﾒﾆｭｰ */
	SELECT @deleteCount = COUNT(*) FROM [M_生産管理対象ﾒﾆｭｰ]
	WHERE EXISTS
		(SELECT * FROM [作業_企業食材削除対象]
		 WHERE [M_生産管理対象ﾒﾆｭｰ].[企業CD] = @intKigyoCd
		   AND [M_生産管理対象ﾒﾆｭｰ].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_生産管理対象ﾒﾆｭｰ].[持込み食材CD] = [作業_企業食材削除対象].[企業食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_生産管理対象ﾒﾆｭｰ-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_生産管理対象ﾒﾆｭｰ]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_生産管理対象ﾒﾆｭｰ].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_生産管理対象ﾒﾆｭｰ].[企業CD] = aspit.dbo.[作業_企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_生産管理対象ﾒﾆｭｰ].[持込み食材CD] = aspit.dbo.[作業_企業食材削除対象].[企業食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_食材企業単価一覧 */
	SELECT @deleteCount = COUNT(*) FROM [M_食材企業単価一覧]
	WHERE EXISTS
		(SELECT * FROM [作業_企業食材削除対象]
		 WHERE [M_食材企業単価一覧].[企業CD] = @intKigyoCd
		   AND [M_食材企業単価一覧].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_食材企業単価一覧].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_食材企業単価一覧-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_食材企業単価一覧]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_食材企業単価一覧].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_食材企業単価一覧].[企業CD] = aspit.dbo.[作業_企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_食材企業単価一覧].[企業食材CD] = aspit.dbo.[作業_企業食材削除対象].[企業食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_食材別発注制限設定 */
	SELECT @deleteCount = COUNT(*) FROM [M_食材別発注制限設定]
	WHERE EXISTS
		(SELECT * FROM [作業_企業食材削除対象]
		 WHERE [M_食材別発注制限設定].[企業CD] = @intKigyoCd
		   AND [M_食材別発注制限設定].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_食材別発注制限設定].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_食材別発注制限設定-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_食材別発注制限設定]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_食材別発注制限設定].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_食材別発注制限設定].[企業CD] = aspit.dbo.[作業_企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_食材別発注制限設定].[企業食材CD] = aspit.dbo.[作業_企業食材削除対象].[企業食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_食材在庫情報 */
	SELECT @deleteCount = COUNT(*) FROM [M_食材在庫情報]
	WHERE EXISTS
		(SELECT * FROM [作業_企業食材削除対象]
		 WHERE [M_食材在庫情報].[企業CD] = @intKigyoCd
		   AND [M_食材在庫情報].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_食材在庫情報].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_食材在庫情報-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_食材在庫情報]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_食材在庫情報].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_食材在庫情報].[企業CD] = aspit.dbo.[作業_企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_食材在庫情報].[企業食材CD] = aspit.dbo.[作業_企業食材削除対象].[企業食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_食材地区単価 */
	SELECT @deleteCount = COUNT(*) FROM [M_食材地区単価]
	WHERE EXISTS
		(SELECT * FROM [作業_企業食材削除対象]
		 WHERE [M_食材地区単価].[企業CD] = @intKigyoCd
		   AND [M_食材地区単価].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_食材地区単価].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_食材地区単価-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_食材地区単価]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_食材地区単価].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_食材地区単価].[企業CD] = aspit.dbo.[作業_企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_食材地区単価].[企業食材CD] = aspit.dbo.[作業_企業食材削除対象].[企業食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_食材地区単価一覧 */
	SELECT @deleteCount = COUNT(*) FROM [M_食材地区単価一覧]
	WHERE EXISTS
		(SELECT * FROM [作業_企業食材削除対象]
		 WHERE [M_食材地区単価一覧].[企業CD] = @intKigyoCd
		   AND [M_食材地区単価一覧].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_食材地区単価一覧].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_食材地区単価一覧-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_食材地区単価一覧]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_食材地区単価一覧].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_食材地区単価一覧].[企業CD] = aspit.dbo.[作業_企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_食材地区単価一覧].[企業食材CD] = aspit.dbo.[作業_企業食材削除対象].[企業食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_食材店舗単価 */
	SELECT @deleteCount = COUNT(*) FROM [M_食材店舗単価]
	WHERE EXISTS
		(SELECT * FROM [作業_企業食材削除対象]
		 WHERE [M_食材店舗単価].[企業CD] = @intKigyoCd
		   AND [M_食材店舗単価].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_食材店舗単価].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_食材店舗単価-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_食材店舗単価]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_食材店舗単価].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_食材店舗単価].[企業CD] = aspit.dbo.[作業_企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_食材店舗単価].[企業食材CD] = aspit.dbo.[作業_企業食材削除対象].[企業食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_食材店舗単価一覧 */
	SELECT @deleteCount = COUNT(*) FROM [M_食材店舗単価一覧]
	WHERE EXISTS
		(SELECT * FROM [作業_企業食材削除対象]
		 WHERE [M_食材店舗単価一覧].[企業CD] = @intKigyoCd
		   AND [M_食材店舗単価一覧].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_食材店舗単価一覧].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_食材店舗単価一覧-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_食材店舗単価一覧]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_食材店舗単価一覧].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_食材店舗単価一覧].[企業CD] = aspit.dbo.[作業_企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_食材店舗単価一覧].[企業食材CD] = aspit.dbo.[作業_企業食材削除対象].[企業食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_食材管理設定 */
	SELECT @deleteCount = COUNT(*) FROM [M_食材管理設定]
	WHERE EXISTS
		(SELECT * FROM [作業_企業食材削除対象]
		 WHERE [M_食材管理設定].[企業CD] = @intKigyoCd
		   AND [M_食材管理設定].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_食材管理設定].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_食材管理設定-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_食材管理設定]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_食材管理設定].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_食材管理設定].[企業CD] = aspit.dbo.[作業_企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_食材管理設定].[企業食材CD] = aspit.dbo.[作業_企業食材削除対象].[企業食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_ｵｰﾀﾞﾌﾞｯｸ */
	SELECT @deleteCount = COUNT(*) FROM [M_ｵｰﾀﾞﾌﾞｯｸ]
	WHERE EXISTS
		(SELECT * FROM [作業_企業食材削除対象]
		 WHERE [M_ｵｰﾀﾞﾌﾞｯｸ].[企業CD] = @intKigyoCd
		   AND [M_ｵｰﾀﾞﾌﾞｯｸ].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_ｵｰﾀﾞﾌﾞｯｸ].[食材CD] = [作業_企業食材削除対象].[企業食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_ｵｰﾀﾞﾌﾞｯｸ-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_ｵｰﾀﾞﾌﾞｯｸ]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_ｵｰﾀﾞﾌﾞｯｸ].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_ｵｰﾀﾞﾌﾞｯｸ].[企業CD] = aspit.dbo.[作業_企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_ｵｰﾀﾞﾌﾞｯｸ].[食材CD] = aspit.dbo.[作業_企業食材削除対象].[企業食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_ﾚｼﾋﾟ⇒削除対象外 */

	/* MK_企業食材削除履歴 */
	SELECT @deleteCount = COUNT(*) FROM [MK_企業食材削除履歴]
	WHERE EXISTS
		(SELECT * FROM [作業_企業食材削除対象]
		 WHERE [MK_企業食材削除履歴].[企業CD] = @intKigyoCd
		   AND [MK_企業食材削除履歴].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [MK_企業食材削除履歴].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'MK_企業食材削除履歴-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[MK_企業食材削除履歴]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[MK_企業食材削除履歴].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[MK_企業食材削除履歴].[企業CD] = aspit.dbo.[作業_企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[MK_企業食材削除履歴].[企業食材CD] = aspit.dbo.[作業_企業食材削除対象].[企業食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END

	/* M_履歴_企業食材 */
	SELECT @deleteCount = COUNT(*) FROM [M_履歴_企業食材]
	WHERE EXISTS
		(SELECT * FROM [作業_企業食材削除対象]
		 WHERE [M_履歴_企業食材].[企業CD] = @intKigyoCd
		   AND [M_履歴_企業食材].[企業CD] = [作業_企業食材削除対象].[企業CD]
		   AND [M_履歴_企業食材].[企業食材CD] = [作業_企業食材削除対象].[企業食材CD])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_履歴_企業食材-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_履歴_企業食材]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[M_履歴_企業食材].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[M_履歴_企業食材].[企業CD] = aspit.dbo.[作業_企業食材削除対象].[企業CD]'
		SET @sql = @sql + '  AND aspit.dbo.[M_履歴_企業食材].[企業食材CD] = aspit.dbo.[作業_企業食材削除対象].[企業食材CD])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END
	
	
	/* M_業者企業食材_単価 */
	SELECT @deleteCount = COUNT(*) FROM [M_業者企業食材_単価]
	WHERE EXISTS
		(SELECT * FROM [作業_業者企業食材削除対象]
		 WHERE [作業_業者企業食材削除対象].[企業CD] = @intKigyoCd
		   AND [作業_業者企業食材削除対象].[食材ID] = [M_業者企業食材_単価].[食材ID])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_業者企業食材_単価-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_業者企業食材_単価]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_業者企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[作業_業者企業食材削除対象].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[作業_業者企業食材削除対象].[食材ID] = aspit.dbo.[M_業者企業食材_単価].[食材ID])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END
	
	/* M_履歴_業者企業食材_単価 */
	SELECT @deleteCount = COUNT(*) FROM [M_履歴_業者企業食材_単価]
	WHERE EXISTS
		(SELECT * FROM [作業_業者企業食材削除対象]
		 WHERE [作業_業者企業食材削除対象].[企業CD] = @intKigyoCd
		   AND [作業_業者企業食材削除対象].[食材ID] = [M_履歴_業者企業食材_単価].[食材ID])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'M_履歴_業者企業食材_単価-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[M_履歴_業者企業食材_単価]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_業者企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[作業_業者企業食材削除対象].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[作業_業者企業食材削除対象].[食材ID] = aspit.dbo.[M_履歴_業者企業食材_単価].[食材ID])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END
	
	/* TMP_M_業者企業食材_1次承認 */
	SELECT @deleteCount = COUNT(*) FROM [TMP_M_業者企業食材_1次承認]
	WHERE EXISTS
		(SELECT * FROM [作業_業者企業食材削除対象]
		 WHERE [作業_業者企業食材削除対象].[企業CD] = @intKigyoCd
		   AND [作業_業者企業食材削除対象].[食材ID] = [TMP_M_業者企業食材_1次承認].[食材ID])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'TMP_M_業者企業食材_1次承認-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[TMP_M_業者企業食材_1次承認]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_業者企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[作業_業者企業食材削除対象].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[作業_業者企業食材削除対象].[食材ID] = aspit.dbo.[TMP_M_業者企業食材_1次承認].[食材ID])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END
	
	/* TMP_M_業者企業食材_単価_1次承認 */
	SELECT @deleteCount = COUNT(*) FROM [TMP_M_業者企業食材_単価_1次承認]
	WHERE EXISTS
		(SELECT * FROM [作業_業者企業食材削除対象]
		 WHERE [作業_業者企業食材削除対象].[企業CD] = @intKigyoCd
		   AND [作業_業者企業食材削除対象].[食材ID] = [TMP_M_業者企業食材_単価_1次承認].[食材ID])
	IF @deleteCount <> 0
	BEGIN
		SET @fileName = 'TMP_M_業者企業食材_単価_1次承認-' + CAST(@intKigyoCd AS varchar) + '-' + @timeStamp + '.csv'

		SET @sql =        'SELECT * FROM aspit.dbo.[TMP_M_業者企業食材_単価_1次承認]'
		SET @sql = @sql + ' WHERE EXISTS'
		SET @sql = @sql + ' (SELECT *'
		SET @sql = @sql + '  FROM  aspit.dbo.[作業_業者企業食材削除対象]'
		SET @sql = @sql + '  WHERE aspit.dbo.[作業_業者企業食材削除対象].[企業CD] = ' + CAST(@intKigyoCd AS varchar)
		SET @sql = @sql + '  AND aspit.dbo.[作業_業者企業食材削除対象].[食材ID] = aspit.dbo.[TMP_M_業者企業食材_単価_1次承認].[食材ID])'

		SET @bcpCmd = 'bcp "' + @sql + '" queryout "'
		SET @bcpCmd = @bcpCmd + @filePath + @fileName + '" -c -t , -r \n -U sa -P sa'

		EXEC master..xp_cmdshell @bcpCmd
	END
	

/* xp_cmdshell の無効化 */
EXEC sp_configure 'xp_cmdshell', 0
 /* 拡張構成オプションの無効化 */
EXEC sp_configure 'show advanced options', 0
RECONFIGURE

END
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
