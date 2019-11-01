/************************************************************************
 *  オブジェクト: [VAK_日別売上2_営業日確定_登録_事前入力考慮]
 *  備考        : [PZ_営業日確定_登録]での日報事前入力データを加味したA_日別売上Fの作成に利用
 *  更新履歴    : Rev 18.1.31 No.17_084 売上日報、金種入力対応(s-812) 新規作成 by 吉村み
 *              : Rev 18.4.12 No.18_019 売上データダウンロード項目追加の件(s-843) by 藤本
 ************************************************************************/

if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VAK_日別売上2_営業日確定_登録_事前入力考慮]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VAK_日別売上2_営業日確定_登録_事前入力考慮]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

CREATE     VIEW VAK_日別売上2_営業日確定_登録_事前入力考慮

AS

SELECT
	WAK_履歴F.作成日時
	, WAK_履歴F.SESSIONID
	, AK_日別売上F.企業CD
	, AK_日別売上F.店舗CD
	, WAK_履歴F.旧売上日
	, WAK_履歴F.新売上日 AS 売上日
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F2.販促対象売上      ,0) + ISNULL(AK_日別売上F2.販促対象売上  ,0)     ELSE ISNULL(A_日報事前入力F2.販促対象売上      ,ISNULL(AK_日別売上F2.販促対象売上  ,0)    ) END AS 販促対象売上
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F2.立替金            ,0) + ISNULL(AK_日別売上F2.立替金        ,0)     ELSE ISNULL(A_日報事前入力F2.立替金            ,ISNULL(AK_日別売上F2.立替金        ,0)    ) END AS 立替金
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F2.領収証発行金額    ,0) + ISNULL(AK_日別売上F2.領収証発行金額,0)     ELSE ISNULL(A_日報事前入力F2.領収証発行金額    ,ISNULL(AK_日別売上F2.領収証発行金額,0)    ) END AS 領収証発行金額
	, ISNULL(AK_日別売上F2.報告除外数            ,0) AS 報告除外数            
	, ISNULL(AK_日別売上F2.報告除外金額          ,0) AS 報告除外金額          
	, ISNULL(AK_日別売上F2.店内飲食合計内税抜    ,0) AS 店内飲食合計内税抜    
	, ISNULL(AK_日別売上F2.店内飲食合計内税込    ,0) AS 店内飲食合計内税込    
	, ISNULL(AK_日別売上F2.店内飲食外税対象      ,0) AS 店内飲食外税対象      
	, ISNULL(AK_日別売上F2.店内飲食内税対象内税抜,0) AS 店内飲食内税対象内税抜
	, ISNULL(AK_日別売上F2.店内飲食内税対象内税込,0) AS 店内飲食内税対象内税込
	, ISNULL(AK_日別売上F2.店内飲食非課税対象    ,0) AS 店内飲食非課税対象    
	, ISNULL(AK_日別売上F2.ﾃｲｸｱｳﾄ合計内税抜      ,0) AS ﾃｲｸｱｳﾄ合計内税抜      
	, ISNULL(AK_日別売上F2.ﾃｲｸｱｳﾄ合計内税込      ,0) AS ﾃｲｸｱｳﾄ合計内税込      
	, ISNULL(AK_日別売上F2.ﾃｲｸｱｳﾄ外税対象        ,0) AS ﾃｲｸｱｳﾄ外税対象        
	, ISNULL(AK_日別売上F2.ﾃｲｸｱｳﾄ内税対象内税抜  ,0) AS ﾃｲｸｱｳﾄ内税対象内税抜  
	, ISNULL(AK_日別売上F2.ﾃｲｸｱｳﾄ内税対象内税込  ,0) AS ﾃｲｸｱｳﾄ内税対象内税込  
	, ISNULL(AK_日別売上F2.ﾃｲｸｱｳﾄ非課税対象      ,0) AS ﾃｲｸｱｳﾄ非課税対象      
	, ISNULL(AK_日別売上F2.店頭売上合計内税抜    ,0) AS 店頭売上合計内税抜    
	, ISNULL(AK_日別売上F2.店頭売上合計内税込    ,0) AS 店頭売上合計内税込    
	, ISNULL(AK_日別売上F2.店頭売上外税対象      ,0) AS 店頭売上外税対象      
	, ISNULL(AK_日別売上F2.店頭売上内税対象内税抜,0) AS 店頭売上内税対象内税抜
	, ISNULL(AK_日別売上F2.店頭売上内税対象内税込,0) AS 店頭売上内税対象内税込
	, ISNULL(AK_日別売上F2.店頭売上非課税対象    ,0) AS 店頭売上非課税対象    
	, ISNULL(AK_日別売上F2.店内飲食客数          ,0) AS 店内飲食客数          
	, ISNULL(AK_日別売上F2.ﾃｲｸｱｳﾄ客数            ,0) AS ﾃｲｸｱｳﾄ客数            
	, ISNULL(AK_日別売上F2.店内飲食のみ取引客数  ,0) AS 店内飲食のみ取引客数  
	, ISNULL(AK_日別売上F2.ﾃｲｸｱｳﾄのみ取引客数    ,0) AS ﾃｲｸｱｳﾄのみ取引客数    
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F2.ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数 ,0) + ISNULL(AK_日別売上F2.ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数 ,0) ELSE ISNULL(A_日報事前入力F2.ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数 ,ISNULL(AK_日別売上F2.ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数 ,0)) END AS ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F2.ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額 ,0) + ISNULL(AK_日別売上F2.ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額 ,0) ELSE ISNULL(A_日報事前入力F2.ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額 ,ISNULL(AK_日別売上F2.ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額 ,0)) END AS ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F2.会計前一括取消件数,0) + ISNULL(AK_日別売上F2.会計前一括取消件数,0) ELSE ISNULL(A_日報事前入力F2.会計前一括取消件数,ISNULL(AK_日別売上F2.会計前一括取消件数,0)) END AS 会計前一括取消件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F2.会計前一括取消金額,0) + ISNULL(AK_日別売上F2.会計前一括取消金額,0) ELSE ISNULL(A_日報事前入力F2.会計前一括取消金額,ISNULL(AK_日別売上F2.会計前一括取消金額,0)) END AS 会計前一括取消金額
	, ISNULL(AK_日別売上F2.売上種別１セパレート前客数,0) AS 売上種別１セパレート前客数
	, ISNULL(AK_日別売上F2.売上種別１セパレート後客数,0) AS 売上種別１セパレート後客数
	, ISNULL(AK_日別売上F2.売上種別１商品売上計		 ,0) AS 売上種別１商品売上計
	, ISNULL(AK_日別売上F2.売上種別２セパレート前客数,0) AS 売上種別２セパレート前客数
	, ISNULL(AK_日別売上F2.売上種別２セパレート後客数,0) AS 売上種別２セパレート後客数
	, ISNULL(AK_日別売上F2.売上種別２商品売上計		 ,0) AS 売上種別２商品売上計
	, ISNULL(AK_日別売上F2.売上種別３セパレート前客数,0) AS 売上種別３セパレート前客数
	, ISNULL(AK_日別売上F2.売上種別３セパレート後客数,0) AS 売上種別３セパレート後客数
	, ISNULL(AK_日別売上F2.売上種別３商品売上計		 ,0) AS 売上種別３商品売上計
	, ISNULL(AK_日別売上F2.売上種別４セパレート前客数,0) AS 売上種別４セパレート前客数
	, ISNULL(AK_日別売上F2.売上種別４セパレート後客数,0) AS 売上種別４セパレート後客数
	, ISNULL(AK_日別売上F2.売上種別４商品売上計		 ,0) AS 売上種別４商品売上計
	, ISNULL(AK_日別売上F2.売上種別５セパレート前客数,0) AS 売上種別５セパレート前客数
	, ISNULL(AK_日別売上F2.売上種別５セパレート後客数,0) AS 売上種別５セパレート後客数
	, ISNULL(AK_日別売上F2.売上種別５商品売上計		 ,0) AS 売上種別５商品売上計
	, ISNULL(AK_日別売上F2.売上種別６セパレート前客数,0) AS 売上種別６セパレート前客数
	, ISNULL(AK_日別売上F2.売上種別６セパレート後客数,0) AS 売上種別６セパレート後客数
	, ISNULL(AK_日別売上F2.売上種別６商品売上計		 ,0) AS 売上種別６商品売上計
	, AK_日別売上F.ﾕｰｻﾞID
	, AK_日別売上F.更新日付
FROM AK_日別売上F
INNER JOIN WAK_履歴F
ON WAK_履歴F.企業CD = AK_日別売上F.企業CD
AND WAK_履歴F.店舗CD = AK_日別売上F.店舗CD
AND WAK_履歴F.旧売上日 = AK_日別売上F.売上日
AND WAK_履歴F.処理ﾌﾗｸﾞ = 0
INNER JOIN M_企業修正
ON M_企業修正.企業CD = AK_日別売上F.企業CD
LEFT JOIN AK_日別売上F2
ON AK_日別売上F2.企業CD = AK_日別売上F.企業CD
AND AK_日別売上F2.店舗CD = AK_日別売上F.店舗CD
AND AK_日別売上F2.売上日 = AK_日別売上F.売上日
LEFT JOIN A_日報事前入力F2
ON A_日報事前入力F2.企業CD = WAK_履歴F.企業CD
AND A_日報事前入力F2.店舗CD = WAK_履歴F.店舗CD
AND A_日報事前入力F2.売上日 = WAK_履歴F.新売上日
AND (
	M_企業修正.日報事前入力データ登録区分 = 1  --(上書き)
	OR EXISTS (
		SELECT * 
		FROM A_日報事前入力F
		WHERE A_日報事前入力F.企業CD = A_日報事前入力F2.企業CD
		AND A_日報事前入力F.店舗CD = A_日報事前入力F2.店舗CD
		AND A_日報事前入力F.売上日 = A_日報事前入力F2.売上日
		AND A_日報事前入力F.合算済み区分 = 0  --(未合算)
	)
)
WHERE (AK_日別売上F2.企業CD IS NOT NULL OR A_日報事前入力F2.企業CD IS NOT NULL)


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO