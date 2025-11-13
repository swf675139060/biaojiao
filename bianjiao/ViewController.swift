//
//  ViewController.swift
//  bianjiao
//
//  Created by shenwenfeng on 2025/3/25.
//

import UIKit
import AVFoundation
import UIKit

class ZoomControl: UIView {
    private let circleView = UIImageView()
    private var startAngle: CGFloat = 0
    private var currentRotation: CGFloat = 0
    private var startPoint: CGPoint = .zero
    private var isExpanded = false
    private let expandedSize: CGFloat = UIScreen.main.bounds.width
    private let normalSize: CGFloat = 40
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        // 初始化为小圆形
        self.frame.size = CGSize(width: normalSize, height: normalSize)
        self.layer.cornerRadius = normalSize/2
        self.clipsToBounds = true
        
        // 设置圆形视图
        circleView.frame = CGRect(x: 0, y: 0, width: expandedSize, height: expandedSize)
        circleView.image = UIImage(named: "psyimage")
        circleView.center = CGPoint(x: normalSize/2, y: normalSize/2)
        addSubview(circleView)
        
        // 添加长按手势
        let longPressGesture = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress))
        longPressGesture.minimumPressDuration = 0.3
        addGestureRecognizer(longPressGesture)
        
        // 添加拖动手势
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan))
        circleView.isUserInteractionEnabled = true
        circleView.addGestureRecognizer(panGesture)
    }
    
    @objc private func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
        if gesture.state == .began {
            toggleExpand()
        }
        
        let touchPoint = gesture.location(in: self)
        
        handleGesture(touchPoint, state: gesture.state)

    }
    
    private func toggleExpand() {
        isExpanded.toggle()
        let newSize = isExpanded ? expandedSize : normalSize
        
        UIView.animate(withDuration: 0.3) {
            self.frame.size = CGSize(width: newSize, height: newSize)
            self.center = self.superview?.center ?? .zero
            self.layer.cornerRadius = newSize/2
            self.circleView.center = CGPoint(x: newSize/2, y: newSize/2)
        }
    }
    
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard isExpanded else { return }
        let touchPoint = gesture.location(in: self)
        handleGesture(touchPoint, state: gesture.state)

    }
    
    
    @objc private func handleGesture(_ touchPoint: CGPoint, state: UIGestureRecognizer.State) {
        guard isExpanded else { return }
        
        switch state {
        case .began:
            startPoint = touchPoint
            
        case .changed:
            // 计算x方向滑动距离，改为正值使方向一致
            let xDistance = touchPoint.x - startPoint.x
            print("xDistance: \(xDistance)")
            
            // 计算旋转角度（移除负号）
            var rotationAngle = (xDistance / 150) * (80 * .pi / 180)
            print("rotationAngle: \(rotationAngle)")
            
            rotationAngle += currentRotation
            if rotationAngle > 0 {
                rotationAngle = 0
            }
            if rotationAngle < -80 * .pi / 180 {
                rotationAngle = -80 * .pi / 180
            }
            
            print("rotationAngle: \(rotationAngle)")
            // 更新旋转
            circleView.transform = CGAffineTransform(rotationAngle: rotationAngle)
            
        case .ended, .cancelled:
            currentRotation = circleView.transform.angle
            
            
            print("currentRotation: \(currentRotation)")
            //2秒后恢复原状
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                self.toggleExpand()
            }
            
        default:
            break
        }
    }
    
}

// 添加扩展来获取 transform 的角度
extension CGAffineTransform {
    var angle: CGFloat {
        return atan2(b, a)
    }
}

class ViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .red
        
        let zoomControl = ZoomControl(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
        zoomControl.center = view.center
        view.addSubview(zoomControl)
    }
}


//class ViewController: UIViewController {
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        
//        view.backgroundColor = .red
//       
//        let topPoint = CGPoint(x: 150, y: 50)
//        let rightPoint = CGPoint(x: 250, y: 150)
//        let bottomPoint = CGPoint(x: 150, y: 250)
//        let leftPoint = CGPoint(x: 50, y: 150)
//
//        
//        // 绘制圆形
//        self.drawCircle(topPoint: topPoint, rightPoint: rightPoint, bottomPoint: bottomPoint, leftPoint: leftPoint)
//
//        
//        
//    }
//    
//    
//    func drawCircle(topPoint: CGPoint, rightPoint: CGPoint, bottomPoint: CGPoint, leftPoint: CGPoint) {
//        // 计算圆心
//        let centerX = (rightPoint.x + leftPoint.x) / 2
//        let centerY = (topPoint.y + bottomPoint.y) / 2
//        
//        // 计算半径（取水平和垂直方向的最小值）
//        let horizontalRadius = (rightPoint.x - leftPoint.x) / 2
//        let verticalRadius = (topPoint.y - bottomPoint.y) / 2
//        let radius = min(abs(horizontalRadius), abs(verticalRadius))
//        
//        // 创建圆形路径
//        let circlePath = UIBezierPath(arcCenter: CGPoint(x: centerX, y: centerY),
//                                      radius: radius,
//                                      startAngle: 0,
//                                      endAngle: 2 * .pi,
//                                      clockwise: true)
//        
//        // 清除之前的图层
//        self.view.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
//        
//        // 创建形状图层
//        let shapeLayer = CAShapeLayer()
//        shapeLayer.path = circlePath.cgPath
//        shapeLayer.strokeColor = UIColor.green.cgColor
//        shapeLayer.fillColor = UIColor.clear.cgColor
//        shapeLayer.lineWidth = 2
//        
//        // 添加圆形到视图
//        self.view.layer.addSublayer(shapeLayer)
//    }
//    
//    
//    
//    
//    
//    
//    
//}
