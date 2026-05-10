module Main where

import Test.Hspec

main :: IO ()
main = hspec $ do
  describe "MCP Protocol" $ do
    it "should be implementable" $ do
      True `shouldBe` True
