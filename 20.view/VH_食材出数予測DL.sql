if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VH_食材出数予測DL]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VH_食材出数予測DL]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

--*************************************************************
--****** オブジェクト : ビュー VH_食材出数予測DL
--****** 更新履歴 　　: 2006/08/03 新規作成 yamamura.
--*************************************************************

CREATE        VIEW VH_食材出数予測DL
AS

SELECT 
	 H_ﾒﾆｭｰ出数予測F.企業CD
	,M_店舗.業態CD
	,M_業態.業態名称
	,M_店舗.地区CD
	,M_地区.地区名称
	,H_ﾒﾆｭｰ出数予測F.店舗CD
	,M_店舗.店舗名称
	,H_ﾒﾆｭｰ出数予測F.部門CD
	,M_部門.部門名称
	,H_ﾒﾆｭｰ出数予測F.期間FROM
	,H_ﾒﾆｭｰ出数予測F.期間TO
	,H_食材出数予測F.期間
	,VM_店舗使用ﾒﾆｭｰ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
	,VM_店舗使用ﾒﾆｭｰ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
	,VM_店舗使用ﾒﾆｭｰ.ﾒﾆｭｰ部門CD
	,VM_店舗使用ﾒﾆｭｰ.ﾒﾆｭｰ部門名称
	,H_ﾒﾆｭｰ出数予測F.ﾒﾆｭｰCD
	,VM_店舗使用ﾒﾆｭｰ.ﾒﾆｭｰ名称
	,VM_店舗使用ﾒﾆｭｰ.ﾒﾆｭｰ開始日
	,VM_店舗使用ﾒﾆｭｰ.ﾒﾆｭｰ終了日
	,H_ﾒﾆｭｰ出数予測F.日出品予測
	,H_食材出数予測F.基本食材CD
	,M_基本食材.食材略称 基本食材名称
	,M_企業食材.大分類CD
	,M_企業食材.中分類CD
	,H_食材出数予測F.企業食材CD
	,M_企業食材.企業食材名称
	,H_食材出数予測F.仕入先CD
	,M_仕入先.仕入先名称
	,H_食材出数予測F.業者食材CD
	,H_食材出数予測F.ﾚｼﾋﾟ使用数量
	,H_食材出数予測F.日使用数量
	,H_食材出数予測F.調理単位期間使用量
	,CASE WHEN H_食材出数予測F.調理単位区分=0 THEN TMP_基本調理単位.単位名称 ELSE TMP_企業調理単位.単位名称 END 調理単位
	,H_食材出数予測F.在庫単位期間使用量
	,TMP_在庫単位.単位名称 在庫単位
	,VM_店舗使用ﾒﾆｭｰ.業店区分

FROM H_ﾒﾆｭｰ出数予測F

LEFT JOIN H_食材出数予測F
  ON H_ﾒﾆｭｰ出数予測F.企業CD=H_食材出数予測F.企業CD
 AND H_ﾒﾆｭｰ出数予測F.店舗CD=H_食材出数予測F.店舗CD
 AND H_ﾒﾆｭｰ出数予測F.部門CD=H_食材出数予測F.部門CD
 AND H_ﾒﾆｭｰ出数予測F.期間FROM=H_食材出数予測F.期間FROM
 AND H_ﾒﾆｭｰ出数予測F.期間TO=H_食材出数予測F.期間TO
 AND H_ﾒﾆｭｰ出数予測F.ﾒﾆｭｰCD=H_食材出数予測F.ﾒﾆｭｰCD

LEFT JOIN M_店舗
  ON H_ﾒﾆｭｰ出数予測F.企業CD=M_店舗.企業CD
 AND H_ﾒﾆｭｰ出数予測F.店舗CD=M_店舗.店舗CD

LEFT JOIN M_地区
  ON M_地区.企業CD=M_店舗.企業CD
 AND M_地区.地区CD=M_店舗.地区CD

LEFT JOIN M_業態
  ON M_業態.企業CD=M_店舗.企業CD
 AND M_業態.業態CD=M_店舗.業態CD

LEFT JOIN M_部門
  ON H_ﾒﾆｭｰ出数予測F.企業CD=M_部門.企業CD
 AND H_ﾒﾆｭｰ出数予測F.店舗CD=M_部門.店舗CD
 AND H_ﾒﾆｭｰ出数予測F.部門CD=M_部門.部門CD

LEFT JOIN VM_店舗使用ﾒﾆｭｰ
  ON H_ﾒﾆｭｰ出数予測F.企業CD=VM_店舗使用ﾒﾆｭｰ.企業CD
 AND H_ﾒﾆｭｰ出数予測F.店舗CD=VM_店舗使用ﾒﾆｭｰ.店舗CD
 AND H_ﾒﾆｭｰ出数予測F.ﾒﾆｭｰCD=VM_店舗使用ﾒﾆｭｰ.ﾒﾆｭｰCD

LEFT JOIN M_企業食材
  ON H_食材出数予測F.企業CD=M_企業食材.企業CD
 AND H_食材出数予測F.企業食材CD=M_企業食材.企業食材CD

LEFT JOIN M_基本食材
  ON H_食材出数予測F.企業CD=M_基本食材.企業CD
 AND H_食材出数予測F.基本食材CD=M_基本食材.基本食材CD

LEFT JOIN M_単位 TMP_基本調理単位
  ON M_基本食材.調理単位CD=TMP_基本調理単位.単位CD

LEFT JOIN M_単位 TMP_企業調理単位
  ON M_企業食材.調理単位CD=TMP_企業調理単位.単位CD

LEFT JOIN M_仕入先
  ON H_食材出数予測F.仕入先CD=M_仕入先.仕入先CD

LEFT JOIN M_業者企業食材
  ON H_食材出数予測F.企業CD=M_業者企業食材.企業CD
 AND H_食材出数予測F.仕入先CD=M_業者企業食材.業者CD
 AND H_食材出数予測F.業者食材CD=M_業者企業食材.業者食材CD

LEFT JOIN M_単位 TMP_在庫単位
  ON M_業者企業食材.単価単位=TMP_在庫単位.単位CD


WHERE
     VM_店舗使用ﾒﾆｭｰ.ﾒﾆｭｰ開始日<=H_ﾒﾆｭｰ出数予測F.期間FROM
 AND VM_店舗使用ﾒﾆｭｰ.ﾒﾆｭｰ終了日>=H_ﾒﾆｭｰ出数予測F.期間TO

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

