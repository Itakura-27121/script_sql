/*ΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣ
//  関数名		: VJ_受注データDL					 
//  版数		: 001								 
//  機能概要	: ダウンロード用			 			 
//  更新履歴	: 2002/10/08 Ver 1.0.0 新規作成 BY 宮城
//  更新履歴	: 2002/12/24 Ver 1.1.0 食材CD変更対応(AP対応) BY 山村
//  更新履歴	: 2004/05/14 Ver 4.5.14 受注分のみＤＬできるように修正 BY 山村
//  更新履歴	: Rev 11.11.29 店舗名が表示されない場合がある不具合を修正 by 田坂
//ΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣ*/
if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VJ_受注データDL]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VJ_受注データDL]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE    VIEW VJ_受注データDL

AS

SELECT
    S_入出荷予定伝票HF.企業伝票番号 AS 伝票番号
    , S_入出荷予定伝票HF.企業CD AS 発注企業コード
    , M_企業.企業名称 AS 発注企業名
    , S_入出荷予定伝票HF.店舗CD AS 店舗コード
    , M_店舗.店舗名称 AS 店舗名称
    , S_入出荷予定伝票HF.部門CD AS 部門コード
    , S_入出荷予定伝票HF.伝票区分 AS 伝票区分
    , S_入出荷予定伝票HF.発注日 AS 発注日
    , S_入出荷予定伝票HF.仕入日 AS 納品日
    , S_入出荷予定伝票HF.仕入先CD AS 受注企業コード
    , M_仕入先.仕入先略称 AS 受注企業名
    , S_入出荷予定伝票HF.仕入先営業所CD AS 受注企業営業所コード
    , CASE 
        WHEN S_入出荷予定伝票HF.仕入日 < VM_企業店舗食材.新仕入先開始日 
        THEN VM_企業店舗食材.発注区分 
        ELSE VM_企業店舗食材.新発注区分 
        END AS 発注区分
    , S_入出荷予定伝票HF.科目CD AS 科目コード
    , S_入出荷予定伝票MF.行番号
    , S_入出荷予定伝票MF.企業食材CD AS 企業商品コード
    , S_入出荷予定伝票MF.業者食材CD AS 仕入先商品コード
    , CASE 
        WHEN S_入出荷予定伝票HF.仕入日 < VM_企業店舗食材.新仕入先開始日 
        THEN 業者食材名称 
        ELSE 新業者食材名称 
        END AS 商品名
    , CASE 
        WHEN S_入出荷予定伝票HF.仕入日 < VM_企業店舗食材.新仕入先開始日 
        THEN 規格 
        ELSE 新規格 
        END AS 規格
    , CASE 
        WHEN S_入出荷予定伝票HF.仕入日 < VM_企業店舗食材.新仕入先開始日 
        THEN 発注入数 
        ELSE 新発注入数 
        END AS 発注単位数
    , S_入出荷予定伝票MF.発注数量 AS 発注ロット数
    , CASE 
        WHEN S_入出荷予定伝票HF.仕入日 < VM_企業店舗食材.新仕入先開始日 
        THEN W_発注単位.単位名称 
        ELSE W_新発注単位.単位名称 
        END AS 発注単位
    , S_入出荷予定伝票MF.出荷数量 AS 数量
    , S_入出荷予定伝票MF.仕入単価 AS 原単価
    , S_入出荷予定伝票MF.仕入金額 AS 原価金額 
FROM
    S_入出荷予定伝票MF 
    LEFT JOIN M_企業 
        ON S_入出荷予定伝票MF.企業CD = M_企業.企業CD 
    LEFT JOIN S_入出荷予定伝票HF 
        ON S_入出荷予定伝票MF.企業CD = S_入出荷予定伝票HF.企業CD 
        AND S_入出荷予定伝票MF.企業伝票番号 = S_入出荷予定伝票HF.企業伝票番号 
    LEFT JOIN M_仕入先 
        ON S_入出荷予定伝票HF.仕入先CD = M_仕入先.仕入先CD 
    LEFT JOIN VM_企業店舗食材 
        ON S_入出荷予定伝票HF.企業CD = VM_企業店舗食材.企業CD 
        AND S_入出荷予定伝票HF.店舗CD = VM_企業店舗食材.店舗CD 
        AND S_入出荷予定伝票MF.企業食材CD = VM_企業店舗食材.企業食材CD 
    LEFT JOIN M_単位 W_発注単位 
        ON VM_企業店舗食材.発注単位 = W_発注単位.単位CD 
    LEFT JOIN M_単位 W_新発注単位 
        ON VM_企業店舗食材.新発注単位 = W_新発注単位.単位CD 
    LEFT JOIN M_店舗 
        ON S_入出荷予定伝票HF.企業CD = M_店舗.企業CD 
        AND S_入出荷予定伝票HF.店舗CD = M_店舗.店舗CD 
WHERE
    発注日 <> ''

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

