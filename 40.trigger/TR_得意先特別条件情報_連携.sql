USE [aspit] 
GO

/****** Object:  Trigger [dbo].[TR_得意先特別条件情報_連携]    Script Date: 2025/06/06 17:38:22 ******/
SET
    ANSI_NULLS 
        ON 
GO

SET
    QUOTED_IDENTIFIER 
        ON 
GO

CREATE TRIGGER [dbo].[TR_得意先特別条件情報_連携] 
    ON [dbo].[T_WF_得意先特別条件情報] FOR 
INSERT,UPDATE AS 
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■    関数名      :    TR_得意先特別条件情報_連携
■    機能概要    :    T_WF_得意先特別条件情報変更時の履歴保持対応
■    備考        :
■    更新履歴    :  Rev 25.6.6 V2A9-415 V2A9-415 得意先特別条件設定を利用したリベート管理機能開発（s-1179） by 戸田     
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
BEGIN 
/* INSERT時の処理 */

INSERT 
INTO T_WF_得意先特別条件情報_連携( 
    申請NO
    , 枝番
    , 連携区分
    , ステータスCD
    , ステータス更新日時
    , 仕入先CD
    , 仕入先担当者CD
    , 仕入先通知メールアドレス
    , 企業CD
    , 店舗CD
    , 企業担当者
    , 依頼日
    , 回答希望日
    , 得意先コード
    , 得意先名
    , 商品コード
    , 商品名
    , 入数
    , 通常NET
    , 条件額
    , 最終NET
    , 通常NET入力可否フラグ
    , 条件額入力可否フラグ
    , 最終NET入力可否フラグ
    , 開始日
    , 終了日
    , 継続区分
    , 仕入先提示_通常NET
    , 仕入先提示_条件額
    , 仕入先提示_最終NET
    , 仕入先提示_開始日
    , 仕入先提示_終了日
    , コメント
    , 仕入先提示_コメント
    , ﾕｰｻﾞID
    , 更新日付
) 
SELECT
    INSERTED.申請NO
    , INSERTED.枝番
    , 0
    , INSERTED.ステータスCD
    , INSERTED.ステータス更新日時
    , INSERTED.仕入先CD
    , INSERTED.仕入先担当者CD
    , INSERTED.仕入先通知メールアドレス
    , INSERTED.企業CD
    , INSERTED.店舗CD
    , INSERTED.企業担当者
    , INSERTED.依頼日
    , INSERTED.回答希望日
    , INSERTED.得意先コード
    , INSERTED.得意先名
    , INSERTED.商品コード
    , INSERTED.商品名
    , INSERTED.入数
    , INSERTED.通常NET
    , INSERTED.条件額
    , INSERTED.最終NET
    , INSERTED.通常NET入力可否フラグ
    , INSERTED.条件額入力可否フラグ
    , INSERTED.最終NET入力可否フラグ
    , INSERTED.開始日
    , INSERTED.終了日
    , INSERTED.継続区分
    , INSERTED.仕入先提示_通常NET
    , INSERTED.仕入先提示_条件額
    , INSERTED.仕入先提示_最終NET
    , INSERTED.仕入先提示_開始日
    , INSERTED.仕入先提示_終了日
    , INSERTED.コメント
    , INSERTED.仕入先提示_コメント
    , INSERTED.ﾕｰｻﾞID
    , INSERTED.更新日付 
FROM
    INSERTED
    WHERE NOT EXISTS(
    SELECT 1 FROM DELETED WHERE DELETED.申請No = INSERTED.申請No AND DELETED.枝番 = INSERTED.枝番
    );

/* UPDATE時の処理 */
INSERT 
INTO T_WF_得意先特別条件情報_連携( 
    申請NO
    , 枝番
    , 連携区分
    , ステータスCD
    , ステータス更新日時
    , 仕入先CD
    , 仕入先担当者CD
    , 仕入先通知メールアドレス
    , 企業CD
    , 店舗CD
    , 企業担当者
    , 依頼日
    , 回答希望日
    , 得意先コード
    , 得意先名
    , 商品コード
    , 商品名
    , 入数
    , 通常NET
    , 条件額
    , 最終NET
    , 通常NET入力可否フラグ
    , 条件額入力可否フラグ
    , 最終NET入力可否フラグ
    , 開始日
    , 終了日
    , 継続区分
    , 仕入先提示_通常NET
    , 仕入先提示_条件額
    , 仕入先提示_最終NET
    , 仕入先提示_開始日
    , 仕入先提示_終了日
    , コメント
    , 仕入先提示_コメント
    , ﾕｰｻﾞID
    , 更新日付
) 
SELECT
    INSERTED.申請NO
    , INSERTED.枝番
    , 0
    , INSERTED.ステータスCD
    , INSERTED.ステータス更新日時
    , INSERTED.仕入先CD
    , INSERTED.仕入先担当者CD
    , INSERTED.仕入先通知メールアドレス
    , INSERTED.企業CD
    , INSERTED.店舗CD
    , INSERTED.企業担当者
    , INSERTED.依頼日
    , INSERTED.回答希望日
    , INSERTED.得意先コード
    , INSERTED.得意先名
    , INSERTED.商品コード
    , INSERTED.商品名
    , INSERTED.入数
    , INSERTED.通常NET
    , INSERTED.条件額
    , INSERTED.最終NET
    , INSERTED.通常NET入力可否フラグ
    , INSERTED.条件額入力可否フラグ
    , INSERTED.最終NET入力可否フラグ
    , INSERTED.開始日
    , INSERTED.終了日
    , INSERTED.継続区分
    , INSERTED.仕入先提示_通常NET
    , INSERTED.仕入先提示_条件額
    , INSERTED.仕入先提示_最終NET
    , INSERTED.仕入先提示_開始日
    , INSERTED.仕入先提示_終了日
    , INSERTED.コメント
    , INSERTED.仕入先提示_コメント
    , INSERTED.ﾕｰｻﾞID
    , INSERTED.更新日付 
FROM
    DELETED 
    LEFT JOIN INSERTED 
        ON DELETED.申請No = INSERTED.申請No 
        AND DELETED.枝番 = INSERTED.枝番 
WHERE
    DELETED.ステータスCD <> INSERTED.ステータスCD 
    AND INSERTED.ﾕｰｻﾞID <> 'TTP120' END 
GO

ALTER TABLE [dbo].[T_WF_得意先特別条件情報] ENABLE TRIGGER [TR_得意先特別条件情報_連携] 
GO
