if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VM_企業食材一覧]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VM_企業食材一覧]
GO


SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: VM_企業食材一覧
//  版数		: 001
//  機能概要		: 企業食材一覧用
//  引数		: 
//  戻り値		:
//  備考		:
//  更新履歴　	: 2002/08/13 Rev 2.0.0 by 宮城
//  更新履歴　	: 2003/12/23 Rev 3.12.23 レスポンス改善 by 山村
//  更新履歴　	: 2004/01/23 Rev 4.1.23 店舗単位、地区単位に複数設定した場合に複数行数出るバグ修正 by 山村
//  更新履歴　	: 2005/02/16 Rev 5.2.16 配送区分等の項目追加 by 元野
//  更新履歴　	: 2013/02/06 Rev 13.2.6 自社管理項目の項目追加 by 渡邉
//  更新履歴　	: 2013/05/28 Rev 13.5.28 ロス管理対象区分の項目追加 by 佐藤
//  更新履歴　	: 2014/06/20 Rev 14.6.20 商品情報管理区分 by 樋野
/⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/


CREATE           VIEW VM_企業食材一覧

AS

SELECT                  ISNULL(dbo.M_企業食材.企業CD, dbo.M_業者企業食材.企業CD) AS 企業CD, ISNULL(dbo.M_企業食材.企業食材CD, 
                                  dbo.M_業者企業食材.企業食材CD) AS 企業食材CD, ISNULL(dbo.M_企業食材.企業食材名称, dbo.M_業者企業食材.企業食材名称) 
                                  AS 企業食材名称, ISNULL(dbo.M_企業食材.企業食材ｶﾅ名称, dbo.M_業者企業食材.企業食材ｶﾅ名称) AS 企業食材ｶﾅ名称, 
                                  ISNULL(dbo.M_企業食材.半製品区分, 0) AS 半製品区分, dbo.M_企業食材.大分類CD, dbo.M_大分類.大分類名称, 
                                  dbo.M_企業食材.中分類CD, dbo.M_中分類.中分類名称, dbo.M_業者企業食材.業者CD, dbo.M_企業仕入先.仕入先略称 AS 業者名称, 
                                  dbo.M_業者企業食材.業者食材CD, dbo.M_業者企業食材.業者食材名称, dbo.M_業者企業食材.業者食材ｶﾅ名称, 
                                  dbo.M_業者企業食材.規格, dbo.M_業者企業食材.規格ｶﾅ名称, dbo.M_業者企業食材.取扱開始日, dbo.M_業者企業食材.取扱終了日, 
                                  dbo.M_業者企業食材.本部旧売価, dbo.M_業者企業食材.店舗旧売価, dbo.M_業者企業食材.新単価開始日, 
                                  dbo.M_業者企業食材.本部新売価, dbo.M_業者企業食材.店舗新売価, dbo.M_業者企業食材.単価単位, 
                                  WK_単価単位.単位名称 AS 単価単位名称, dbo.M_業者企業食材.発注入数, dbo.M_業者企業食材.発注単位, 
                                  WK_発注単位.単位名称 AS 発注単位名称, dbo.M_業者企業食材.消費税区分, dbo.M_業者企業食材.発注区分, 
                                  dbo.M_業者企業食材.物流区分, dbo.M_業者企業食材.諸口区分, dbo.M_業者企業食材.相場品区分, dbo.M_企業食材.配送区分, 
                                  dbo.M_企業食材.配送部門CD, WK_配送部門.配送部門名称, dbo.M_企業食材.調理単位CD, WK_調理単位.単位名称 AS 調理単位名称, 
                                  ISNULL(dbo.M_企業食材.調理倍率, 1) AS 調理倍率, ISNULL(dbo.M_企業食材.廃棄率, 0) AS 廃棄率, 
                                  ISNULL(dbo.M_企業食材.仕入区分, 0) AS 仕入区分, ISNULL(dbo.M_企業食材.経費区分, 0) AS 経費区分, dbo.M_企業食材.棚番CD, 
                                  dbo.M_棚番.棚番名称, dbo.M_企業食材.本部在庫単位, WK_本部在庫単位.単位名称 AS 本部在庫単位名称, 
                                  dbo.M_企業食材.本部発注単位, WK_本部発注単位.単位名称 AS 本部発注単位名称, ISNULL(dbo.M_企業食材.本部入数, 0) 
                                  AS 本部入数, dbo.M_企業食材.新振替単価開始日, dbo.M_企業食材.振替単価適用区分, ISNULL(dbo.M_企業食材.振替単価, 0) 
                                  AS 振替単価, dbo.M_企業食材.新振替単価適用区分, ISNULL(dbo.M_企業食材.新振替単価, 0) AS 新振替単価, 
                                  ISNULL(dbo.M_企業食材.半製品原価, 0) AS 半製品原価, dbo.M_業者企業食材.業者本部旧売価, 
                                  dbo.M_業者企業食材.業者店舗旧売価, dbo.M_業者企業食材.業者新単価開始日, dbo.M_業者企業食材.業者本部新売価, 
                                  dbo.M_業者企業食材.業者店舗新売価, dbo.M_業者企業食材.業者単価単位, dbo.M_業者企業食材.業者発注入数, 
                                  dbo.M_業者企業食材.業者発注単位, dbo.M_業者企業食材.業者消費税区分, dbo.M_業者企業食材.業者発注区分, 
                                  dbo.M_業者企業食材.業者物流区分, dbo.M_業者企業食材.業者相場品区分, CASE WHEN M_企業食材.半製品区分 = 0 OR
                                  M_企業食材.半製品区分 IS NULL THEN CASE WHEN WK_メイン食材.企業CD IS NULL AND WK_新メイン食材.企業CD IS NULL AND 
                                  WK_地区食材.企業CD IS NULL AND WK_新地区食材.企業CD IS NULL AND WK_店舗食材.企業CD IS NULL AND 
                                  WK_新店舗食材.企業CD IS NULL THEN 0 ELSE 1 END ELSE 1 END AS 使用区分, CASE WHEN M_企業食材.半製品区分 = 0 OR
                                  M_企業食材.半製品区分 IS NULL THEN CASE WHEN WK_現行食材.食材ID IS NULL THEN 0 ELSE 1 END ELSE 1 END AS 現使用区分, 
                                  CASE WHEN M_企業食材.半製品区分 = 0 OR
                                  M_企業食材.半製品区分 IS NULL THEN CASE WHEN M_業者企業食材.業者新単価開始日 <> M_業者企業食材.新単価開始日 OR
                                  M_業者企業食材.業者本部旧売価 <> M_業者企業食材.本部旧売価 OR
                                  M_業者企業食材.業者本部新売価 <> M_業者企業食材.本部新売価 OR
                                  M_業者企業食材.業者店舗旧売価 <> M_業者企業食材.店舗旧売価 OR
                                  M_業者企業食材.業者店舗新売価 <> M_業者企業食材.店舗新売価 THEN 1 ELSE 0 END ELSE 0 END AS 単価ｱﾝﾏｯﾁ区分, 
                                  dbo.M_企業食材.新仕入先開始日, dbo.M_業者企業食材.登録日付, dbo.M_業者企業食材.修正日付, 
                                  dbo.M_業者企業食材.企業反映日付, dbo.M_業者企業食材.食材ID, dbo.M_企業食材.商品区分, dbo.M_企業食材.自社管理項目, dbo.M_企業食材.ロス管理対象区分,
                                  dbo.M_業者企業食材.商品情報管理区分
FROM                     dbo.M_業者企業食材 LEFT OUTER JOIN
                                  dbo.M_企業仕入先 ON dbo.M_業者企業食材.企業CD = dbo.M_企業仕入先.企業CD AND 
                                  dbo.M_業者企業食材.業者CD = dbo.M_企業仕入先.仕入先CD LEFT OUTER JOIN
                                  dbo.M_企業食材 ON dbo.M_業者企業食材.企業CD = dbo.M_企業食材.企業CD AND 
                                  dbo.M_業者企業食材.企業食材CD = dbo.M_企業食材.企業食材CD LEFT OUTER JOIN
                                  dbo.M_大分類 ON dbo.M_企業食材.企業CD = dbo.M_大分類.企業CD AND 
                                  dbo.M_企業食材.大分類CD = dbo.M_大分類.大分類CD LEFT OUTER JOIN
                                  dbo.M_中分類 ON dbo.M_企業食材.企業CD = dbo.M_中分類.企業CD AND dbo.M_企業食材.大分類CD = dbo.M_中分類.大分類CD AND
                                   dbo.M_企業食材.中分類CD = dbo.M_中分類.中分類CD LEFT OUTER JOIN
                                      (SELECT                  企業CD, 店舗CD AS 配送部門CD, 店舗名称 AS 配送部門名称
                                            FROM                     dbo.M_店舗
                                            WHERE                   (店舗区分 = 2)) AS WK_配送部門 ON dbo.M_企業食材.企業CD = WK_配送部門.企業CD AND 
                                  dbo.M_企業食材.配送部門CD = WK_配送部門.配送部門CD LEFT OUTER JOIN
                                  dbo.M_単位 AS WK_単価単位 ON dbo.M_業者企業食材.単価単位 = WK_単価単位.単位CD LEFT OUTER JOIN
                                  dbo.M_単位 AS WK_発注単位 ON dbo.M_業者企業食材.発注単位 = WK_発注単位.単位CD LEFT OUTER JOIN
                                  dbo.M_単位 AS WK_調理単位 ON dbo.M_企業食材.調理単位CD = WK_調理単位.単位CD LEFT OUTER JOIN
                                  dbo.M_単位 AS WK_本部在庫単位 ON dbo.M_企業食材.本部在庫単位 = WK_本部在庫単位.単位CD LEFT OUTER JOIN
                                  dbo.M_単位 AS WK_本部発注単位 ON dbo.M_企業食材.本部発注単位 = WK_本部発注単位.単位CD LEFT OUTER JOIN
                                  dbo.M_棚番 ON dbo.M_企業食材.企業CD = dbo.M_棚番.企業CD AND 
                                  dbo.M_企業食材.棚番CD = dbo.M_棚番.棚番CD LEFT OUTER JOIN
                                      (SELECT                  CASE WHEN 新仕入先開始日 < REPLACE(CONVERT(varchar, GETDATE(), 120), '-', '/') 
                                                                              THEN 新食材ID ELSE 旧食材ID END AS 食材ID
                                            FROM                     dbo.M_企業食材 AS M_企業食材_2
                                            GROUP BY          新仕入先開始日, 新食材ID, 旧食材ID) AS WK_現行食材 ON 
                                  dbo.M_業者企業食材.食材ID = WK_現行食材.食材ID LEFT OUTER JOIN
                                  dbo.M_企業食材 AS WK_メイン食材 ON dbo.M_業者企業食材.食材ID = WK_メイン食材.旧食材ID LEFT OUTER JOIN
                                      (SELECT                  企業CD, 企業食材CD, 企業食材名称, 企業食材ｶﾅ名称, 半製品区分, 新仕入先開始日, 旧食材ID, 新食材ID, 
                                                                              大分類CD, 中分類CD, 配送区分, 配送部門CD, 調理単位CD, 調理倍率, 廃棄率, 仕入区分, 経費区分, 棚番CD, 
                                                                              本部在庫単位, 本部発注単位, 本部入数, 新振替単価開始日, 振替単価, 振替単価適用区分, 新振替単価, 
                                                                              新振替単価適用区分, 半製品原価, 本部配送ﾊﾟﾀｰﾝCD, 商品区分, ﾕｰｻﾞID, 更新日付
                                            FROM                     dbo.M_企業食材 AS M_企業食材_1
                                            WHERE                   (新食材ID IS NOT NULL) AND (新食材ID <> 0)) AS WK_新メイン食材 ON 
                                  dbo.M_業者企業食材.食材ID = WK_新メイン食材.新食材ID LEFT OUTER JOIN
                                      (SELECT                  企業CD, 旧食材ID
                                            FROM                     dbo.M_食材地区単価
                                            GROUP BY          企業CD, 旧食材ID) AS WK_地区食材 ON dbo.M_業者企業食材.食材ID = WK_地区食材.旧食材ID LEFT OUTER JOIN
                                      (SELECT                  企業CD, 新食材ID
                                            FROM                     dbo.M_食材地区単価 AS M_食材地区単価_1
                                            WHERE                   (新食材ID IS NOT NULL) AND (新食材ID <> 0)
                                            GROUP BY          企業CD, 新食材ID) AS WK_新地区食材 ON 
                                  dbo.M_業者企業食材.食材ID = WK_新地区食材.新食材ID LEFT OUTER JOIN
                                      (SELECT                  企業CD, 旧食材ID
                                            FROM                     dbo.M_食材店舗単価
                                            GROUP BY          企業CD, 旧食材ID) AS WK_店舗食材 ON dbo.M_業者企業食材.食材ID = WK_店舗食材.旧食材ID LEFT OUTER JOIN
                                      (SELECT                  企業CD, 新食材ID
                                            FROM                     dbo.M_食材店舗単価 AS M_食材店舗単価_1
                                            WHERE                   (新食材ID IS NOT NULL) AND (新食材ID <> 0)
                                            GROUP BY          企業CD, 新食材ID) AS WK_新店舗食材 ON dbo.M_業者企業食材.食材ID = WK_新店舗食材.新食材ID
WHERE                   (CASE WHEN M_企業仕入先.企業CD IS NULL THEN CASE WHEN M_企業食材.半製品区分 = 1 THEN 0 ELSE 1 END ELSE 0 END = 0)
	

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

