/*ΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣ
//  関数名　　　: VJ_受注データDL2
//  版数　　　　: 001
//  機能概要　　: ダウンロード用
//  備考　　　　: "VJ_受注データDL"をコピーして作成(VJ_受注データDLから条件[発注日 <> '']を削除)
//  　　　　　　: tjf010専用
//  更新履歴　　: Rev 12.6.15 新規作成() BY 神田
//               : 2013/01/24 Rev13.1.24 納品先追加対応(広島駅弁当) by 福岡
//               : 2013/01/24 Rev13.12.5 複数便対応 by 内田
//               : Rev 17.6.29  受注照会DL項目の追加　(No.17_022 食材ステータスの確認機能) by 力久
//               : Rev 18.4.25  受注照会(tjf010)DL処理遅延改善 by 末永
//ΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣ*/
if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VJ_受注データDL2]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VJ_受注データDL2]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE    VIEW VJ_受注データDL2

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
    , VM_企業店舗食材.自社管理項目 AS 自社管理項目 
    , M_納品先.納品先CD AS 納品先CD 
    , M_納品先.納品先名称 AS 納品先名称 
    , M_納品先.納品先住所 AS 納品先住所 
	,CASE WHEN S_入出荷予定伝票ｻﾌﾞHF.配送ﾊﾟﾀｰﾝCD IS NULL
		THEN -999
		ELSE S_入出荷予定伝票ｻﾌﾞHF.配送ﾊﾟﾀｰﾝCD
		END AS 配送ﾊﾟﾀｰﾝCD
	,CASE WHEN S_入出荷予定伝票ｻﾌﾞHF.配送ﾊﾟﾀｰﾝCD = 0
		THEN '基本配送' 
		ELSE ISNULL(M_仕入先配送ﾊﾟﾀｰﾝ.配送ﾊﾟﾀｰﾝ名称, '')
		END AS 配送ﾊﾟﾀｰﾝ名称
    , S_入出荷予定伝票ｻﾌﾞHF.ﾋﾟｯｷﾝｸﾞ日 AS ﾋﾟｯｷﾝｸﾞ日
    , S_入出荷予定伝票ｻﾌﾞHF.追加配送区分 AS 発注区分対象
    , S_入出荷予定伝票ｻﾌﾞMF.発注書兼納品書番号 AS 発注書兼納品書番号
    , S_入出荷予定伝票ｻﾌﾞMF.実施日 AS 実施日
    , S_入出荷予定伝票ｻﾌﾞMF.食種名 AS 食種名
    , S_入出荷予定伝票ｻﾌﾞMF.提供時間CD AS 提供時間CD
    , MNT_提供時間.提供時間名称 AS 提供時間名称		
    , S_入出荷予定伝票ｻﾌﾞMF.料理名 AS 料理名
    , S_入出荷予定伝票ｻﾌﾞMF.発注者 AS 発注者
    , S_入出荷予定伝票ｻﾌﾞMF.責任者 AS 責任者 
FROM
    M_企業
    LEFT JOIN S_入出荷予定伝票HF 
        ON S_入出荷予定伝票HF.企業CD = M_企業.企業CD 
	LEFT JOIN S_入出荷予定伝票ｻﾌﾞHF
		ON S_入出荷予定伝票HF.企業CD = S_入出荷予定伝票ｻﾌﾞHF.企業CD
		AND S_入出荷予定伝票HF.企業伝票番号 = S_入出荷予定伝票ｻﾌﾞHF.企業伝票番号
	LEFT JOIN S_入出荷予定伝票MF  
        ON S_入出荷予定伝票MF.企業CD = S_入出荷予定伝票HF.企業CD 
        AND S_入出荷予定伝票MF.企業伝票番号 = S_入出荷予定伝票HF.企業伝票番号 
	LEFT JOIN S_入出荷予定伝票ｻﾌﾞMF 
		ON S_入出荷予定伝票ｻﾌﾞMF.企業CD = S_入出荷予定伝票MF.企業CD
		AND S_入出荷予定伝票ｻﾌﾞMF.企業伝票番号 = S_入出荷予定伝票MF.企業伝票番号 
		AND S_入出荷予定伝票ｻﾌﾞMF.行番号 = S_入出荷予定伝票MF.行番号
    LEFT JOIN M_仕入先 
        ON S_入出荷予定伝票HF.仕入先CD = M_仕入先.仕入先CD 
	LEFT JOIN M_店舗 
        ON S_入出荷予定伝票HF.企業CD = M_店舗.企業CD 
        AND S_入出荷予定伝票HF.店舗CD = M_店舗.店舗CD 
    LEFT JOIN M_納品先部門関連付け 
        ON S_入出荷予定伝票HF.企業CD = M_納品先部門関連付け.企業CD 
        AND S_入出荷予定伝票HF.店舗CD = M_納品先部門関連付け.店舗CD 
        AND S_入出荷予定伝票HF.部門CD = M_納品先部門関連付け.部門CD 
    LEFT JOIN M_納品先 
        ON M_納品先部門関連付け.企業CD = M_納品先.企業CD 
        AND M_納品先部門関連付け.納品先CD = M_納品先.納品先CD 
	LEFT JOIN M_仕入先配送ﾊﾟﾀｰﾝ
		ON S_入出荷予定伝票HF.企業CD = M_仕入先配送ﾊﾟﾀｰﾝ.企業CD
		AND S_入出荷予定伝票HF.仕入先CD = M_仕入先配送ﾊﾟﾀｰﾝ.仕入先CD
		AND S_入出荷予定伝票ｻﾌﾞHF.配送ﾊﾟﾀｰﾝCD = M_仕入先配送ﾊﾟﾀｰﾝ.配送ﾊﾟﾀｰﾝCD
    LEFT JOIN MNT_提供時間		
        ON MNT_提供時間.企業CD = S_入出荷予定伝票MF.企業CD
        AND MNT_提供時間.提供時間CD = S_入出荷予定伝票ｻﾌﾞMF.提供時間CD
    LEFT JOIN VM_企業店舗食材
        ON S_入出荷予定伝票HF.企業CD = VM_企業店舗食材.企業CD 
        AND S_入出荷予定伝票HF.店舗CD = VM_企業店舗食材.店舗CD 
        AND S_入出荷予定伝票MF.企業食材CD = VM_企業店舗食材.企業食材CD 
    LEFT JOIN M_単位 W_発注単位 
        ON VM_企業店舗食材.発注単位 = W_発注単位.単位CD 
    LEFT JOIN M_単位 W_新発注単位 
        ON VM_企業店舗食材.新発注単位 = W_新発注単位.単位CD 


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

