//
//  CategoryScrollManager.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 19/12/25.
//


import SwiftUI
import Combine

@MainActor
final class CategoryScrollManager: ObservableObject {
    
    // Состояние для автоматического переключения категорий (вертикальный скролл)
    @Published var scrollContentHeight: CGFloat = 0
    @Published var hasSwitchedCategory: Bool = false
    @Published var hasSwitchedCategoryBack: Bool = false
    @Published var isInitialLoad: Bool = true
    @Published var lastScrollOffset: CGFloat = 0
    
    // Состояние для горизонтального скролла (верхний список - большие превью)
    @Published var scrollContentWidth: CGFloat = 0
    @Published var hasSwitchedCategoryHorizontal: Bool = false
    @Published var hasSwitchedCategoryBackHorizontal: Bool = false
    @Published var isInitialLoadHorizontal: Bool = true
    @Published var lastScrollOffsetHorizontal: CGFloat = 0
    @Published var horizontalContentMargins: CGFloat = 0 // contentMargins для горизонтального скролла
    
    // Состояние для нижнего списка (маленькие превью 96x96)
    @Published var bottomScrollContentWidth: CGFloat = 0
    @Published var hasSwitchedCategoryBottom: Bool = false
    @Published var hasSwitchedCategoryBackBottom: Bool = false
    @Published var isInitialLoadBottom: Bool = true
    @Published var lastScrollOffsetBottom: CGFloat = 0
    
    // Направление последнего переключения категории (для правильного скролла)
    @Published var lastSwitchDirection: SwitchDirection? = nil
    
    enum SwitchDirection {
        case next
        case previous
    }
    
    // Порог для переключения категории при overscroll (в точках)
    private let overscrollThreshold: CGFloat = 50
    private let overHorizontalSrollThreshold: CGFloat = 25 // для верхнего списка (большие превью)
    private let overBottomHorizontalSrollThreshold: CGFloat = 25 // для нижнего списка (маленькие превью 96x96)

    // Callbacks для переключения категорий
    var onSwitchToNext: (() -> Void)?
    var onSwitchToPrevious: (() -> Void)?
    
    func updateContentHeight(_ height: CGFloat) {
        if height > 0 {
            scrollContentHeight = height
        }
    }
    
    func updateContentWidth(_ width: CGFloat) {
        if width > 0 {
            scrollContentWidth = width
        }
    }
    
    func updateBottomContentWidth(_ width: CGFloat) {
        if width > 0 {
            bottomScrollContentWidth = width
        }
    }
    
    func updateHorizontalContentMargins(_ margins: CGFloat) {
        horizontalContentMargins = margins
    }
    
    func handleScrollPhaseChange(
        oldPhase: ScrollPhase,
        newPhase: ScrollPhase,
        context: ScrollPhaseChangeContext
    ) {
        guard !isInitialLoad, !hasSwitchedCategory, !hasSwitchedCategoryBack else {
            return
        }
        guard scrollContentHeight > 0 else {
            return
        }
        
        let visibleRect = context.geometry.visibleRect
        let scrollViewHeight = visibleRect.height
        let scrollOffset = visibleRect.origin.y
        
        // Игнорируем начальное состояние после пересоздания ScrollView (когда оба offset = 0)
        // Это происходит после .id() изменения, когда ScrollView пересоздается
        if scrollOffset == 0 && lastScrollOffset == 0 {
            // Это начальное состояние, ждем первого реального движения
            return
        }
        
        let isScrollingDown = scrollOffset > lastScrollOffset
        lastScrollOffset = scrollOffset
        
        let isContentFitsOnScreen = scrollContentHeight <= scrollViewHeight
        let isActivelyScrolling = newPhase == .tracking || newPhase == .interacting || newPhase == .decelerating
        
        // Проверяем перетягивание вверх (для возврата к предыдущей категории)
        if !isScrollingDown && isActivelyScrolling && !hasSwitchedCategoryBack {
            if isContentFitsOnScreen {
                let overscrollUp = scrollOffset < 0 ? -scrollOffset : 0
                if overscrollUp >= overscrollThreshold {
                    hasSwitchedCategoryBack = true
                    onSwitchToPrevious?()
                    return
                }
            } else {
                let isAtTop = scrollOffset <= overscrollThreshold
                let isPullingUp = scrollOffset < overscrollThreshold / 2
                
                if isAtTop && isPullingUp {
                    hasSwitchedCategoryBack = true
                    onSwitchToPrevious?()
                    return
                }
            }
        }
        
        // Проверяем перетягивание вниз (для перехода к следующей категории)
        if isContentFitsOnScreen {
            if scrollOffset > overscrollThreshold && isScrollingDown && isActivelyScrolling && !hasSwitchedCategory {
                hasSwitchedCategory = true
                onSwitchToNext?()
            }
        } else {
            let maxScrollOffset = scrollContentHeight - scrollViewHeight
            let overscroll = scrollOffset - maxScrollOffset
            
            if overscroll >= overscrollThreshold && isActivelyScrolling && !hasSwitchedCategory {
                hasSwitchedCategory = true
                onSwitchToNext?()
            }
        }
    }
    
    func resetScrollState() {
        hasSwitchedCategory = false
        hasSwitchedCategoryBack = false
        lastScrollOffset = 0
        scrollContentHeight = 0 // Сбрасываем высоту контента для пересчета
        isInitialLoad = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.isInitialLoad = false
        }
    }
    
    func initializeScrollState() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.isInitialLoad = false
        }
    }
    
    // MARK: - Horizontal Scroll Handling
   
    func handleHorizontalScrollPhaseChange(
        oldPhase: ScrollPhase,
        newPhase: ScrollPhase,
        context: ScrollPhaseChangeContext
    ) {
        guard !isInitialLoadHorizontal,
              !hasSwitchedCategoryHorizontal,
              !hasSwitchedCategoryBackHorizontal
        else { return }

        guard scrollContentWidth > 0 else { return }

        let visibleRect = context.geometry.visibleRect
        let scrollViewWidth = visibleRect.width
        let x = visibleRect.origin.x

        // Игнорируем старт ScrollView
        if x == 0 && lastScrollOffsetHorizontal == 0 {
            return
        }

        let prevX = lastScrollOffsetHorizontal
        lastScrollOffsetHorizontal = x

        // Определяем направление скролла
        // Важно: сравниваем изменения, но учитываем, что x может быть отрицательным из-за contentMargins
        let isScrollingRight = x > prevX
        let isScrollingLeft  = x < prevX
        
        // Специальная проверка: если prevX = 0 (или близко к 0) и x становится отрицательным,
        // это может быть начало скролла вправо из-за contentMargins, а не скролл влево
        // Игнорируем такой случай, если это не реальный overscroll влево
        let prevXNearZero = abs(prevX) < 10 // prevX близко к 0
        let xBecomesNegative = prevXNearZero && x < 0
        
        // Дополнительная проверка: если оба значения отрицательные, но x становится менее отрицательным,
        // это тоже скролл вправо (x приближается к 0)
        let bothNegative = x < 0 && prevX < 0
        let xLessNegative = bothNegative && abs(x) < abs(prevX) // x ближе к 0, чем prevX
        
        // Игнорируем случай, когда x становится отрицательным от 0 (это может быть contentMargins)
        // Только если это не реальный overscroll влево (x не слишком отрицательный)
        let ignoreNegativeFromZero = xBecomesNegative && abs(x) < 100 // не слишком большой overscroll
        
        let actualScrollingRight = isScrollingRight || xLessNegative
        let actualScrollingLeft = isScrollingLeft && !xLessNegative && !ignoreNegativeFromZero

        let isContentFitsOnScreen = scrollContentWidth <= scrollViewWidth
        let isActivelyScrolling =
            newPhase == .tracking ||
            newPhase == .interacting ||
            newPhase == .decelerating
        
        // DEBUG: Детальные логи для понимания направления
        print("🔍 Direction Debug:")
        print("   x: \(x)")
        print("   prevX: \(prevX)")
        print("   isActivelyScrolling: \(isActivelyScrolling)")
        print("   newPhase: \(newPhase)")
        print("   x > prevX: \(x > prevX) → isScrollingRight: \(isScrollingRight)")
        print("   x < prevX: \(x < prevX) → isScrollingLeft: \(isScrollingLeft)")
        print("   prevXNearZero: \(prevXNearZero) (abs(prevX)=\(abs(prevX)))")
        print("   xBecomesNegative: \(xBecomesNegative)")
        print("   bothNegative: \(bothNegative)")
        print("   xLessNegative: \(xLessNegative) (abs(x)=\(abs(x)) < abs(prevX)=\(abs(prevX)))")
        print("   ignoreNegativeFromZero: \(ignoreNegativeFromZero)")
        print("   actualScrollingRight: \(actualScrollingRight)")
        print("   actualScrollingLeft: \(actualScrollingLeft)")
        print("   difference: \(x - prevX)")
        
        // Игнорируем отскоки - проверяем направление только при активном скролле
        if isActivelyScrolling {
            if actualScrollingLeft {
                print("   ✅ LEFT (x уменьшается, активно скроллим)")
            }
            
            if actualScrollingRight {
                print("   ✅ RIGHT (x увеличивается, активно скроллим)")
            }
            
            if !actualScrollingLeft && !actualScrollingRight {
                print("   ⚠️ NO CHANGE (x == prevX, но активно скроллим)")
            }
        } else {
            print("   ⚠️ NOT actively scrolling (ignoring direction)")
        }
        
        // Проверяем перетягивание влево (swipe left to right) - для возврата к предыдущей категории
        if actualScrollingLeft && isActivelyScrolling && !hasSwitchedCategoryBackHorizontal {
            // Проверяем реальный overscroll влево (x < 0)
            if x < 0 {
                let overscrollLeft = -x
                if overscrollLeft >= overHorizontalSrollThreshold {
                    hasSwitchedCategoryBackHorizontal = true
                    lastSwitchDirection = .previous
                    onSwitchToPrevious?()
                    return
                }
            }
        }

        // Проверяем перетягивание вправо (swipe right to left) - для перехода к следующей категории
        if actualScrollingRight && isActivelyScrolling && !hasSwitchedCategoryHorizontal {
            if isContentFitsOnScreen {
                if x > overHorizontalSrollThreshold {
                    hasSwitchedCategoryHorizontal = true
                    lastSwitchDirection = .next
                    onSwitchToNext?()
                }
            } else {
                // Учитываем contentMargins (если они есть)
                // scrollContentWidth - это ширина HStack без margins
                // Реальная ширина контента = scrollContentWidth + horizontalContentMargins
                let actualContentWidth = scrollContentWidth + horizontalContentMargins
                let maxScrollOffset = actualContentWidth - scrollViewWidth
                let overscroll = x - maxScrollOffset
                
                if overscroll >= overHorizontalSrollThreshold {
                    hasSwitchedCategoryHorizontal = true
                    lastSwitchDirection = .next
                    onSwitchToNext?()
                }
            }
        }
    }

    
    func resetHorizontalScrollState() {
        hasSwitchedCategoryHorizontal = false
        hasSwitchedCategoryBackHorizontal = false
        lastScrollOffsetHorizontal = 0
        scrollContentWidth = 0
        horizontalContentMargins = 0
        isInitialLoadHorizontal = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.isInitialLoadHorizontal = false
        }
    }
    
    func initializeHorizontalScrollState() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.isInitialLoadHorizontal = false
        }
    }
    
    // MARK: - Bottom Horizontal Scroll Handling (для нижнего списка маленьких превью)
    
    func handleBottomHorizontalScrollPhaseChange(
        oldPhase: ScrollPhase,
        newPhase: ScrollPhase,
        context: ScrollPhaseChangeContext
    ) {
        guard !isInitialLoadBottom,
              !hasSwitchedCategoryBottom,
              !hasSwitchedCategoryBackBottom else { return }

        guard bottomScrollContentWidth > 0 else { return }

        let visibleRect = context.geometry.visibleRect
        let scrollWidth = visibleRect.width
        let x = visibleRect.origin.x

        let prevX = lastScrollOffsetBottom
        lastScrollOffsetBottom = x

        let isRight = x > prevX
        let isLeft = x < prevX

        let isActive = newPhase == .tracking || newPhase == .interacting || newPhase == .decelerating

        /// ВАЖНО: контент не заполняет экран → maxOffset = 0
        let maxOffset = max(0, bottomScrollContentWidth - scrollWidth)
        let contentFits = bottomScrollContentWidth <= scrollWidth

        // MARK: - Переход назад (влево)
        if isLeft && isActive && !hasSwitchedCategoryBackBottom {

            if contentFits {
                // overscroll влево, когда контент не скроллится
                let overscrollLeft = max(0, -x)

                if overscrollLeft >= overBottomHorizontalSrollThreshold {
                    hasSwitchedCategoryBackBottom = true
                    lastSwitchDirection = .previous
                    onSwitchToPrevious?()
                    return
                }
            } else {
                // обычный режим
                if x <= overBottomHorizontalSrollThreshold {
                    hasSwitchedCategoryBackBottom = true
                    lastSwitchDirection = .previous
                    onSwitchToPrevious?()
                    return
                }
            }
        }

        // MARK: - Переход вперёд (вправо)
        if isRight && isActive && !hasSwitchedCategoryBottom {

            if contentFits {
                // Если список короче экрана → нет долистывания → смотрим только overscroll
                let overscroll = x

                if overscroll >= overBottomHorizontalSrollThreshold {
                    hasSwitchedCategoryBottom = true
                    lastSwitchDirection = .next
                    onSwitchToNext?()
                    return
                }
            } else {
                // Обычный режим: долистал → overscroll
                let reachedEnd = x >= maxOffset - 8
                let overscroll = x - maxOffset

                if reachedEnd && overscroll >= overBottomHorizontalSrollThreshold {
                    hasSwitchedCategoryBottom = true
                    lastSwitchDirection = .next
                    onSwitchToNext?()
                    return
                }
            }
        }
    }

    
    func resetBottomHorizontalScrollState() {
        hasSwitchedCategoryBottom = false
        hasSwitchedCategoryBackBottom = false
        lastScrollOffsetBottom = 0
        bottomScrollContentWidth = 0
        isInitialLoadBottom = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.isInitialLoadBottom = false
        }
    }
    
    func initializeBottomHorizontalScrollState() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.isInitialLoadBottom = false
        }
    }

}
