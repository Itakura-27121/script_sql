if exists (select * from dbo.sysobjects where id = object_id(N'dbo.VM_企業業者食材一覧') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view dbo.VM_企業業者食材一覧
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--*************************************************************
--****** オブジェクト : ビュー VM_企業業者食材一覧
--****** 更新履歴     : Rev 14.6.24  新規作成 by 西野
--******              : Rev 14.9.4   条件句「商品情報管理区分 = 0」を削除 by 西野
--******              : Rev 20.11.13 No.165 食の安心情報サービスへのアレルゲン一覧表の機能追加（s-1037） by 鈴木
--*************************************************************

CREATE VIEW VM_企業業者食材一覧

AS

SELECT M_業者企業食材.業者CD AS 業者CD
     , M_業者企業食材.業者食材CD AS 業者食材CD  
     , M_業者企業食材.業者食材名称 AS 業者食材名称
     , M_業者企業食材.業者食材ｶﾅ名称 AS 業者食材ｶﾅ名称
     , M_業者企業食材.規格 AS 規格
     , IsNull(M_企業食材.企業CD, M_業者企業食材.企業CD) AS 企業CD
     , IsNull(M_企業食材.企業食材名称, M_業者企業食材.企業食材名称) AS 企業食材名称
     , IsNull(M_企業食材.企業食材CD, M_業者企業食材.企業食材CD) AS 企業食材CD
     , IsNull(M_企業食材.企業食材ｶﾅ名称, M_業者企業食材.企業食材ｶﾅ名称) AS 企業食材ｶﾅ名称
     , IsNull(M_企業食材.半製品区分, 0) AS 半製品区分
     , IsNull(M_企業食材.新仕入先開始日, '9999/99/99') AS 新仕入先開始日
     , IsNull(M_企業食材.旧食材ID, 0) AS 旧食材ID
     , IsNull(M_企業食材.新食材ID, 0) AS 新食材ID
     , IsNull(M_企業食材.大分類CD, 0) AS 大分類CD
     , IsNull(M_企業食材.中分類CD, 0) AS 中分類CD
     , IsNull(M_企業食材.商品区分, 0) AS 商品区分
     , IsNull(M_企業食材.半製品取扱開始日, '0000/00/00') AS 半製品取扱開始日
     , IsNull(M_企業食材.半製品取扱終了日, '9999/99/99') AS 半製品取扱終了日
     , M_業者企業食材.取扱開始日
     , M_業者企業食材.取扱終了日
     , IsNull(M_業者企業食材.企業反映日付, '') AS 企業反映日付
     , M_業者企業食材.商品情報管理区分
     , M_仕入先.仕入先名称
  FROM M_業者企業食材
  LEFT JOIN M_企業食材
    ON M_企業食材.企業CD = M_業者企業食材.企業CD
   AND M_企業食材.企業食材CD = M_業者企業食材.企業食材CD
  LEFT JOIN M_仕入先
    ON M_仕入先.仕入先CD = M_業者企業食材.業者CD

 GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
